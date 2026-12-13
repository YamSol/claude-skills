---
name: admin-task-runner
description: This skill should be used when the user asks to "run this as admin", "install software", "uninstall a program", "change a Windows service", "edit the registry", "modify system settings", or otherwise requests a task that requires elevated Windows administrator privileges. Assumes Claude Code is already running elevated. Creates a System Restore point, snapshots system state, and backs up specific files/registry keys before each step, then snapshots again after, so any change can be audited or rolled back.
version: 0.1.0
---

# Admin Task Runner

Execute Windows administrative tasks (installs, service changes, registry edits, config
changes) with a paper trail: a restore point plus before/after state snapshots and targeted
backups for anything modified. Assume the current session already runs elevated — do not
re-prompt for elevation on individual commands.

Elevation removes the *permission* barrier, not the judgment one. Still confirm with the user
before any step that is destructive or hard to reverse (uninstalling software, deleting data,
disabling a service something else depends on) even though it can technically run without
asking. Restore points and backups make mistakes recoverable; they don't make it fine to skip
asking about consequential steps.

## Log Layout

For each task, create one timestamped run directory and keep everything for that task inside it:

```
%USERPROFILE%\AdminTaskLogs\<yyyyMMdd-HHmmss>-<short-task-slug>\
├── before\              # Save-SystemState.ps1 output, Label "before"
├── after\               # Save-SystemState.ps1 output, Label "after"
├── backups\             # Backup-Path.ps1 output, one subfolder/file per modified path
└── summary.md           # what changed, restore point sequence number, rollback steps
```

Compute the run directory once at the start of a task and reuse it for every step within
that task.

## Workflow

1. **Scope the task.** Identify exactly what will change (files, registry keys, services,
   packages). If the scope is unclear or the blast radius is large, ask before proceeding.

2. **Create the run directory**, then run `scripts/New-RestorePoint.ps1` with a description
   naming the task, e.g.:
   ```powershell
   & "$SkillDir\scripts\New-RestorePoint.ps1" -Description "Before installing Foo"
   ```
   Note the returned `SequenceNumber` — it's needed to roll back later via
   `Restore-Computer -RestorePoint <n>`. If restore point creation fails (System Restore
   disabled, unsupported SKU), tell the user and fall back to backups/snapshots alone rather
   than blocking the task.

3. **Snapshot pre-change state** into `<run>\before\`:
   ```powershell
   & "$SkillDir\scripts\Save-SystemState.ps1" -OutDir "<run>\before" -Label "before"
   ```

4. **Back up every specific file or registry key about to be touched** into `<run>\backups\`,
   one call per path, *before* modifying it:
   ```powershell
   & "$SkillDir\scripts\Backup-Path.ps1" -Path "HKLM:\SOFTWARE\SomeApp" -BackupDir "<run>\backups"
   & "$SkillDir\scripts\Backup-Path.ps1" -Path "C:\ProgramData\SomeApp\config.xml" -BackupDir "<run>\backups"
   ```

5. **Perform the actual admin task** (install/uninstall, `Set-Service`, `reg add`, edit config
   files, etc.), one logical step at a time. For a multi-step task, it's fine to snapshot once
   before the whole task and once after, rather than between every micro-step — reserve
   per-step backups for the specific paths each step modifies.

6. **Snapshot post-change state** into `<run>\after\`:
   ```powershell
   & "$SkillDir\scripts\Save-SystemState.ps1" -OutDir "<run>\after" -Label "after"
   ```

7. **Write `<run>\summary.md`** covering: what was changed and why, the restore point sequence
   number, which files/registry keys were backed up and where, and the exact rollback command
   (`Restore-Computer -RestorePoint <n>` and/or `reg import <backup>.reg` / copy the backed-up
   file back). Report this summary to the user rather than leaving it only on disk.

8. **Diff before/after** when useful for the report (e.g. `Compare-Object` on the two
   `*-services.csv` files) to call out exactly what changed, instead of asking the user to
   read raw CSVs.

## Notes

- `$SkillDir` above is this skill's own directory: use the base directory reported when the
  skill is loaded (it lives inside the plugin cache when installed from the `yamsol-skills`
  marketplace), not a hard-coded `~/.claude/skills` path.
- `Checkpoint-Computer` is throttled to one restore point per 24h on consumer Windows;
  `New-RestorePoint.ps1` temporarily clears that throttle for its own call and restores the
  prior value afterward, so it's safe to call once per task even in the same day.
- These scripts only read state and copy files/registry data — they never delete or modify
  anything themselves. The actual task-specific commands (install, `Set-Service`, `reg add`,
  etc.) are run separately, outside these scripts.
