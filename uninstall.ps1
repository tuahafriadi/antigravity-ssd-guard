# SSD Build Guard - uninstaller
# Removes the plugin folder only. HDD caches and environment variables are not touched.
$ErrorActionPreference = 'Stop'
$pluginDir = Join-Path $env:USERPROFILE '.gemini\config\plugins\ssd-build-guard'
if (Test-Path $pluginDir) {
    Remove-Item $pluginDir -Recurse -Force
    Write-Host "Removed: $pluginDir" -ForegroundColor Green
    Write-Host 'Restart Antigravity so the rule is no longer loaded.'
} else {
    Write-Host 'SSD Build Guard is not installed.'
}
Write-Host 'Environment variables (CARGO_TARGET_DIR, npm_config_cache, etc.) remain intact. Remove them manually via "Edit environment variables for your account" if needed.'
