# ==============================================================================
# SubTrack - Cloudflare High-Speed Public Demonstration Tunnel
# ==============================================================================

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  SubTrack Cloudflare High-Speed Demonstration Tunnel     " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$cloudflaredPath = Join-Path $PSScriptRoot "cloudflared.exe"
if (-not (Test-Path $cloudflaredPath)) {
    Write-Host "[+] Downloading Cloudflare Tunnel binary..." -ForegroundColor Yellow
    curl.exe -L -o $cloudflaredPath https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-windows-amd64.exe
}

Write-Host "[+] Launching High-Speed Cloudflare Tunnel on Port 5173..." -ForegroundColor Green
& "$cloudflaredPath" tunnel --url http://localhost:5173
