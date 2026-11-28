# ==============================================================================
# SubTrack - Live Public Demonstration Tunnel
# Generates an instant, live HTTPS URL for the evaluator or faculty to test SubTrack
# ==============================================================================

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host "  SubTrack Live Demonstration Tunnel Generator            " -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. Check if Frontend is currently running on port 5173
$portCheck = Get-NetTCPConnection -LocalPort 5173 -State Listen -ErrorAction SilentlyContinue

if (-not $portCheck) {
    Write-Host "[!] Note: Frontend (Port 5173) is not currently running." -ForegroundColor Yellow
    Write-Host "    Make sure to run .\start-all.ps1 first so your microservices & UI are active.`n" -ForegroundColor Yellow
}

Write-Host "[+] Connecting to public tunnel provider..." -ForegroundColor Green
Write-Host "[+] Your Live Demonstration URL will appear below:" -ForegroundColor Green
Write-Host "----------------------------------------------------------" -ForegroundColor DarkGray

# 2. Run localtunnel
npx --yes localtunnel --port 5173
