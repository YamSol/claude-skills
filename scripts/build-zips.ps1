# Gera um .zip por skill em dist/, no formato que o claude.ai aceita
# (Settings > Capabilities > Skills > Upload skill).
# Uso: pwsh ./scripts/build-zips.ps1            (todas as skills)
#      pwsh ./scripts/build-zips.ps1 exemplo    (so uma)

param([string[]]$Skill)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$skillsDir = Join-Path $root 'skills'
$dist = Join-Path $root 'dist'
New-Item -ItemType Directory -Force $dist | Out-Null

$targets = if ($Skill) { $Skill } else { (Get-ChildItem $skillsDir -Directory).Name }

foreach ($name in $targets) {
    $src = Join-Path $skillsDir $name
    if (-not (Test-Path (Join-Path $src 'SKILL.md'))) {
        Write-Warning "Pulando '$name': nao tem SKILL.md"
        continue
    }
    $zip = Join-Path $dist "$name.zip"
    if (Test-Path $zip) { Remove-Item $zip -Force }
    # O zip contem a pasta da skill na raiz: <name>/SKILL.md
    Compress-Archive -Path $src -DestinationPath $zip
    Write-Host "OK  dist/$name.zip"
}
