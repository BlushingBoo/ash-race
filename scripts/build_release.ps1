param(
    [Parameter(Mandatory = $true)]
    [string]$Version
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$Repo = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
$Dist = Join-Path $Repo "dist"
$VerNum = $Version.TrimStart("v")
$Tag = "v$VerNum"

if (Test-Path $Dist) { Remove-Item -Recurse -Force $Dist }
New-Item -ItemType Directory -Path $Dist | Out-Null

# 1. Compute canonical LF-normalized SHA-256 build_hash (must match race_main.gd & race_loader.gd)
$CoreScripts = @("race_blocks.gd", "race_gen.gd", "race_main.gd", "race_net.gd", "race_ui.gd", "race_world.gd")
$sha = [System.Security.Cryptography.SHA256]::Create()
$ms = New-Object System.IO.MemoryStream
$utf8 = New-Object System.Text.UTF8Encoding($false)
foreach ($f in $CoreScripts) {
    $raw = [System.IO.File]::ReadAllText((Join-Path $Repo "ash_race\$f"), $utf8) -replace "`r`n", "`n"
    $chunk = $utf8.GetBytes("$f`n$raw`n")
    $ms.Write($chunk, 0, $chunk.Length)
}
$hashBytes = $sha.ComputeHash($ms.ToArray())
$BuildHash = ([BitConverter]::ToString($hashBytes) -replace "-", "").ToLower().Substring(0, 8)
$ms.Dispose()
$sha.Dispose()

# 2. Write manifest.json for zero-restart auto-updater
$BaseUrl = "https://github.com/BlushingBoo/ash-race/releases/download/$Tag"
$FilesMap = [ordered]@{}
foreach ($f in $CoreScripts) {
    $FilesMap[$f] = "$BaseUrl/$f"
    Copy-Item -Force (Join-Path $Repo "ash_race\$f") (Join-Path $Dist $f)
}
$ManifestObj = [ordered]@{
    version    = $Tag
    build_hash = $BuildHash
    files      = $FilesMap
}
$ManifestJson = $ManifestObj | ConvertTo-Json -Depth 4
[System.IO.File]::WriteAllText((Join-Path $Dist "manifest.json"), $ManifestJson, $utf8)

# 3. Build Inno Setup EXE
$iscc = Join-Path $env:LOCALAPPDATA "Programs\Inno Setup 6\ISCC.exe"
if (-not (Test-Path $iscc)) { $iscc = "C:\Program Files (x86)\Inno Setup 6\ISCC.exe" }
if (Test-Path $iscc) {
    & $iscc "/DMyAppVersion=$VerNum" (Join-Path $Repo "installer\ash_race.iss")
    if ($LASTEXITCODE -ne 0) { throw "ISCC failed with exit code $LASTEXITCODE" }
} else {
    Write-Warning "Inno Setup (ISCC.exe) not found; skipping Setup EXE."
}

# 4. Build Windows ZIP
$stage = Join-Path $Dist "win_stage"
New-Item -ItemType Directory -Path $stage | Out-Null
Copy-Item (Join-Path $Repo "install.bat"), (Join-Path $Repo "override.cfg"), (Join-Path $Repo "README.md") $stage
Copy-Item -Recurse (Join-Path $Repo "ash_race") (Join-Path $stage "ash_race")
Compress-Archive -Path (Join-Path $stage "*") -DestinationPath (Join-Path $Dist "AshRace-$Tag.zip") -Force
Remove-Item -Recurse -Force $stage

# 5. Build Linux tar.gz
$lstage = Join-Path $Dist "linux_stage"
New-Item -ItemType Directory -Path $lstage | Out-Null
Copy-Item (Join-Path $Repo "install.sh"), (Join-Path $Repo "override.cfg"), (Join-Path $Repo "README.md") $lstage
Copy-Item -Recurse (Join-Path $Repo "ash_race") (Join-Path $lstage "ash_race")
$tar = Join-Path $env:SystemRoot "System32\tar.exe"
& $tar -czf (Join-Path $Dist "AshRace-$Tag-linux.tar.gz") -C $lstage .
if ($LASTEXITCODE -ne 0) { throw "tar failed with exit code $LASTEXITCODE" }
Remove-Item -Recurse -Force $lstage

Write-Host ""
Write-Host "Built release $Tag (build_hash=$BuildHash) in $Dist :"
Get-ChildItem $Dist | Select-Object Name, Length | Format-Table -AutoSize
