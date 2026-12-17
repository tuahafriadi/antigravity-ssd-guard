# SSD Build Guard - Antigravity installer (Windows PowerShell 5.1+)
# Usage:  powershell -ExecutionPolicy Bypass -File .\install.ps1
#    or:  powershell -ExecutionPolicy Bypass -File .\install.ps1 -HddDrive D

param(
    [string]$HddDrive,
    [int]$ThresholdMB = 500,
    [int]$MinFreeGB = 20
)

$ErrorActionPreference = 'Stop'
$utf8 = New-Object System.Text.UTF8Encoding($false)
$pluginDir = Join-Path $env:USERPROFILE '.gemini\config\plugins\ssd-build-guard'
$rulesDir = Join-Path $pluginDir 'rules'
$sysDrive = $env:SystemDrive.TrimEnd(':')

Write-Host ''
Write-Host '=== SSD Build Guard Installer ===' -ForegroundColor Cyan
Write-Host ''

# List available drives and media type when detectable
$media = @{}
try {
    Get-Partition -ErrorAction Stop | Where-Object DriveLetter | ForEach-Object {
        $d = Get-PhysicalDisk -ErrorAction SilentlyContinue | Where-Object DeviceId -eq $_.DiskNumber
        if ($d) { $media[[string]$_.DriveLetter] = [string]$d.MediaType }
    }
} catch { }

Write-Host 'Detected drives:'
Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Used -ne $null -and $_.Name.Length -eq 1 } | ForEach-Object {
    $free = [math]::Round($_.Free / 1GB, 1)
    $type = if ($media[$_.Name]) { $media[$_.Name] } else { '?' }
    Write-Host ("  {0}:  free {1} GB   media: {2}" -f $_.Name, $free, $type)
}
Write-Host ''

if (-not $HddDrive) {
    $HddDrive = Read-Host 'Enter HDD drive letter for build caches (e.g. D)'
}
$HddDrive = $HddDrive.Trim().TrimEnd(':', '\').ToUpper()

if ($HddDrive -notmatch '^[A-Z]$') { throw "Invalid drive letter: '$HddDrive'" }
if ($HddDrive -eq $sysDrive) { throw "Drive $HddDrive`: is the system drive. Choose a different HDD drive." }
if (-not (Test-Path "$HddDrive`:\")) { throw "Drive $HddDrive`: not found." }

# Verify write access
$probe = "$HddDrive`:\BuildCache\.write-test"
New-Item -ItemType Directory -Force -Path "$HddDrive`:\BuildCache" | Out-Null
[IO.File]::WriteAllText($probe, 'ok')
Remove-Item $probe -Force
New-Item -ItemType Directory -Force -Path "$HddDrive`:\Rust\target-cache" | Out-Null

# Back up any existing installation
if (Test-Path $pluginDir) {
    $bak = "$pluginDir.bak-" + (Get-Date -Format 'yyyyMMdd-HHmmss')
    Copy-Item $pluginDir $bak -Recurse
    Write-Host "Backed up previous version to: $bak" -ForegroundColor Yellow
}
New-Item -ItemType Directory -Force -Path $rulesDir | Out-Null

$pluginJson = @'
{
  "name": "ssd-build-guard",
  "displayName": "SSD Build Guard",
  "version": "1.0.0",
  "description": "Global rule: the agent must ask before builds or installs over {{MB}} MB and offer to redirect caches to the HDD ({{HDD}}:).",
  "suggestedPrompts": [
    "Check SSD free space and current project build cache sizes",
    "Configure this project to use Option A (HDD {{HDD}}:)",
    "Clean intermediate build caches without deleting source code or release artifacts"
  ]
}
'@

$agentsMd = @'
# SSD Build & Storage Guard (Host Policy)

Enforce this storage policy across ALL projects and sessions on this host.

## Drive Roles
- `{{SYS}}:\` (SSD): OS, active source code, and only user-approved performance builds. Minimize heavy writes (TBW) and keep free space healthy.
- `{{HDD}}:\` (HDD): shared build caches, heavy intermediate artifacts, and large dependency stores.

## Mandatory Verification Gate (> {{MB}} MB)
Before ANY compile, build, debug, bundle, package, deploy, docker build, or dependency install
(Rust/Cargo, Tauri, Android/Gradle, Flutter, Electron/Node, Python venv/PyInstaller/ML, etc.)
where the estimated cache, dependency folder, or generated artifacts exceed **{{MB}} MB**
(or whenever `{{SYS}}:\` free space is below {{GB}} GB):

1. STOP and ask the user first. Never silently run heavy builds or installs on `{{SYS}}:\`,
   unless the project is listed under Pre-Approved SSD Projects or the user already chose an option in the current task.
2. Show the estimated size and current `{{SYS}}:\` free space, then offer:
   - **Option A - HDD (`{{HDD}}:\`) [Recommended]**
     - Standard Rust/Cargo: run with `CARGO_TARGET_DIR={{HDD}}:\Rust\target-cache`; copy final release binaries back to the project if needed.
     - Tauri or scripts that hardcode a local `target/`: create an NTFS junction
       `cmd /c mklink /J target "{{HDD}}:\Rust\targets\<project>"` so scripts work unchanged while writes go to `{{HDD}}:\`.
     - Non-Rust (Gradle, Python venv, node_modules, PyInstaller, Docker): redirect to `{{HDD}}:\BuildCache\<project>\`
       via env vars (`GRADLE_USER_HOME`, `PIP_CACHE_DIR`, `UV_CACHE_DIR`, `npm_config_cache`) or a junction.
   - **Option B - SSD (`{{SYS}}:\`)**
     - Only after explicit user confirmation. After release artifacts are produced, offer to clean
       intermediate caches (`deps/`, `incremental/`, `build/`, `debug/`, `node_modules/`, `.venv/`).

## Pre-Approved SSD Projects
<!-- Add absolute project paths that may always build on the SSD without asking, one per line. -->
- (none)

## Lightweight Work (< {{MB}} MB)
Normal code edits, small scripts, static web assets, and documentation need no prompt.

## Cleanup Safety
- Never delete source code, release deliverables (`.exe`, `.msi`, `.apk`, `.zip`, `dist/`, `bundle/`),
  or Antigravity state (`~/.gemini/antigravity/brain`, `conversations`, `~/.gemini/config`).
- Never run a blind `cargo clean` without first preserving final build outputs in `target/`.
- Never run zero-fill shredders or `cipher /w` on the SSD; normal deletion plus Windows TRIM is enough.
'@

function Fill([string]$t) {
    $t.Replace('{{HDD}}', $HddDrive).Replace('{{SYS}}', $sysDrive).Replace('{{MB}}', [string]$ThresholdMB).Replace('{{GB}}', [string]$MinFreeGB)
}

[IO.File]::WriteAllText((Join-Path $pluginDir 'plugin.json'), (Fill $pluginJson), $utf8)
[IO.File]::WriteAllText((Join-Path $rulesDir 'AGENTS.md'), (Fill $agentsMd), $utf8)

Write-Host ''
Write-Host "Installed to: $pluginDir" -ForegroundColor Green
Write-Host "  HDD caches: $HddDrive`:\BuildCache  and  $HddDrive`:\Rust\target-cache"
Write-Host "  Thresholds: $ThresholdMB MB  /  min SSD free space $MinFreeGB GB"
Write-Host ''

# Optional: redirect global user-level build caches to the HDD
$ans = Read-Host 'Also redirect global cargo/npm/pip/uv/gradle caches to the HDD now? (y/N)'
if ($ans -match '^[yY]') {
    $vars = [ordered]@{
        'CARGO_TARGET_DIR' = "$HddDrive`:\Rust\target-cache"
        'npm_config_cache' = "$HddDrive`:\BuildCache\npm"
        'PIP_CACHE_DIR'    = "$HddDrive`:\BuildCache\pip"
        'UV_CACHE_DIR'     = "$HddDrive`:\BuildCache\uv"
        'GRADLE_USER_HOME' = "$HddDrive`:\BuildCache\gradle"
    }
    foreach ($k in $vars.Keys) {
        $old = [Environment]::GetEnvironmentVariable($k, 'User')
        if ($old) { Write-Host "  $k already set ($old), skipped." -ForegroundColor Yellow; continue }
        New-Item -ItemType Directory -Force -Path $vars[$k] | Out-Null
        [Environment]::SetEnvironmentVariable($k, $vars[$k], 'User')
        Write-Host "  $k = $($vars[$k])"
    }
    Write-Host '  Note: existing caches on the SSD are not moved or deleted automatically.' -ForegroundColor Yellow
}

Write-Host ''
Write-Host 'Next steps:' -ForegroundColor Cyan
Write-Host '  1. Restart Antigravity.'
Write-Host '  2. Open Customizations / Plugins and verify "SSD Build Guard" is enabled.'
Write-Host '  3. Test by asking your agent: "Explain the active SSD guard policy on this host".'
Write-Host ''
