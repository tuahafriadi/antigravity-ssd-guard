# SSD Build Guard - uninstaller
# Menghapus folder plugin saja. Cache di HDD dan env var tidak disentuh.
$ErrorActionPreference = 'Stop'
$pluginDir = Join-Path $env:USERPROFILE '.gemini\config\plugins\ssd-build-guard'
if (Test-Path $pluginDir) {
    Remove-Item $pluginDir -Recurse -Force
    Write-Host "Dihapus: $pluginDir" -ForegroundColor Green
    Write-Host 'Restart Antigravity agar rule tidak dimuat lagi.'
} else {
    Write-Host 'SSD Build Guard tidak terpasang.'
}
Write-Host 'Env var (CARGO_TARGET_DIR, npm_config_cache, dll.) tetap ada. Hapus manual lewat "Edit environment variables for your account" bila perlu.'
