# SubTrack Startup Script (Robust Detached Win32 Process Launcher)
Write-Host "Starting SubTrack Microservices Ecosystem..." -ForegroundColor Cyan

# 0. Load .env file if present
$envFile = Join-Path $PSScriptRoot ".env"
if (Test-Path $envFile) {
    Write-Host "Loading environment variables from .env..." -ForegroundColor DarkGray
    Get-Content $envFile | ForEach-Object {
        $line = $_.Trim()
        if ($line -and -not $line.StartsWith("#") -and $line.Contains("=")) {
            $parts = $line.Split("=", 2)
            $varName = $parts[0].Trim()
            $varVal = $parts[1].Trim().Trim('"').Trim("'")
            if (-not [string]::IsNullOrEmpty($varName)) {
                [System.Environment]::SetEnvironmentVariable($varName, $varVal, "Process")
                Set-Item "env:$varName" $varVal
            }
        }
    }
}

# 0b. Validate required security environment variables
$requiredVars = @("JWT_SECRET", "INTERNAL_SERVICE_SECRET", "INTERNAL_GATEWAY_TOKEN")
$missingOrInvalid = @()
foreach ($var in $requiredVars) {
    $val = [System.Environment]::GetEnvironmentVariable($var)
    if ([string]::IsNullOrWhiteSpace($val)) {
        $missingOrInvalid += "$var (missing or empty)"
    } elseif ($val.Length -lt 32) {
        $missingOrInvalid += "$var (too short: must be at least 32 characters / 256 bits)"
    }
}

if ($missingOrInvalid.Count -gt 0) {
    Write-Host "`n[FATAL CONFIGURATION ERROR] Required security environment variables are not properly configured:" -ForegroundColor Red
    foreach ($err in $missingOrInvalid) {
        Write-Host " - $err" -ForegroundColor Yellow
    }
    exit 1
}

# Ensure logs directory exists
$logDir = Join-Path $PSScriptRoot "logs"
if (-not (Test-Path $logDir)) { New-Item -ItemType Directory -Path $logDir | Out-Null }

$javawPath = "C:\Program Files\Java\jdk-21\bin\javaw.exe"
if (-not (Test-Path $javawPath)) {
    $javawPath = "javaw.exe"
}

$jwtSecret = [System.Environment]::GetEnvironmentVariable("JWT_SECRET")
$internalSecret = [System.Environment]::GetEnvironmentVariable("INTERNAL_SERVICE_SECRET")
$gatewayToken = [System.Environment]::GetEnvironmentVariable("INTERNAL_GATEWAY_TOKEN")
$dbUser = [System.Environment]::GetEnvironmentVariable("DB_USERNAME")
if ([string]::IsNullOrEmpty($dbUser)) { $dbUser = "root" }
$dbPass = [System.Environment]::GetEnvironmentVariable("DB_PASSWORD")
if ([string]::IsNullOrEmpty($dbPass)) { $dbPass = "Siva1234" }
$mailEnabled = [System.Environment]::GetEnvironmentVariable("MAIL_ENABLED")
if ([string]::IsNullOrEmpty($mailEnabled)) { $mailEnabled = "true" }
$smtpHost = [System.Environment]::GetEnvironmentVariable("SMTP_HOST")
if ([string]::IsNullOrEmpty($smtpHost)) { $smtpHost = "smtp.gmail.com" }
$smtpPort = [System.Environment]::GetEnvironmentVariable("SMTP_PORT")
if ([string]::IsNullOrEmpty($smtpPort)) { $smtpPort = "587" }
$smtpUser = [System.Environment]::GetEnvironmentVariable("SMTP_USERNAME")
$smtpPass = [System.Environment]::GetEnvironmentVariable("SMTP_PASSWORD")

function Start-DetachedJavaService {
    param(
        [string]$ServiceName,
        [string]$JarPath,
        [string]$SystemProperties,
        [string]$LogName
    )
    Write-Host "Starting $ServiceName..." -ForegroundColor Yellow
    $logFile = Join-Path $logDir "$LogName.log"
    $cmd = "cmd.exe /s /c `"`"$javawPath`" $SystemProperties -jar `"$PSScriptRoot\$JarPath`" > `"$logFile`" 2>&1`""
    $res = Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = $cmd; CurrentDirectory = $PSScriptRoot }
    Write-Host "  -> $ServiceName launched (PID: $($res.ProcessId))" -ForegroundColor DarkGray
}

# 1. Eureka Server
Start-DetachedJavaService -ServiceName "Eureka Server (Port 8761)" -JarPath "eureka-server\target\eureka-server-0.0.1-SNAPSHOT.jar" -SystemProperties "" -LogName "eureka-server"
Start-Sleep -Seconds 12

# 2. User Service
$userProps = "-DJWT_SECRET=$jwtSecret -DINTERNAL_SERVICE_SECRET=$internalSecret -DINTERNAL_GATEWAY_TOKEN=$gatewayToken -DDB_USERNAME=$dbUser -DDB_PASSWORD=$dbPass"
Start-DetachedJavaService -ServiceName "User Service (Port 8081)" -JarPath "user-service\target\user-service-0.0.1-SNAPSHOT.jar" -SystemProperties $userProps -LogName "user-service"

# 3. Payment Service
$paymentProps = "-DINTERNAL_SERVICE_SECRET=$internalSecret -DINTERNAL_GATEWAY_TOKEN=$gatewayToken -DDB_USERNAME=$dbUser -DDB_PASSWORD=$dbPass"
Start-DetachedJavaService -ServiceName "Payment Service (Port 8083)" -JarPath "payment-service\target\payment-service-0.0.1-SNAPSHOT.jar" -SystemProperties $paymentProps -LogName "payment-service"

# 4. Subscription Service
$subProps = "-DINTERNAL_SERVICE_SECRET=$internalSecret -DINTERNAL_GATEWAY_TOKEN=$gatewayToken -DDB_USERNAME=$dbUser -DDB_PASSWORD=$dbPass -DMAIL_ENABLED=$mailEnabled -Dspring.mail.enabled=$mailEnabled -DSMTP_HOST=$smtpHost -DSMTP_PORT=$smtpPort -DSMTP_USERNAME=$smtpUser `"-DSMTP_PASSWORD=$smtpPass`""
Start-DetachedJavaService -ServiceName "Subscription Service (Port 8082)" -JarPath "subscription-service\target\subscription-service-0.0.1-SNAPSHOT.jar" -SystemProperties $subProps -LogName "subscription-service"

# 5. API Gateway
$gatewayProps = "-DJWT_SECRET=$jwtSecret -DINTERNAL_SERVICE_SECRET=$internalSecret -DINTERNAL_GATEWAY_TOKEN=$gatewayToken"
Start-DetachedJavaService -ServiceName "API Gateway (Port 8080)" -JarPath "api-gateway\target\api-gateway-0.0.1-SNAPSHOT.jar" -SystemProperties $gatewayProps -LogName "api-gateway"

# 6. Frontend
Write-Host "Starting Frontend (Port 5173)..." -ForegroundColor Yellow
$frontendDir = Join-Path $PSScriptRoot "frontend"
$frontendLog = Join-Path $logDir "frontend.log"
$frontendCmd = "cmd.exe /s /c `"npx vite --host 0.0.0.0 --port 5173 > `"$frontendLog`" 2>&1`""
$frontendRes = Invoke-CimMethod -ClassName Win32_Process -MethodName Create -Arguments @{ CommandLine = $frontendCmd; CurrentDirectory = $frontendDir }
Write-Host "  -> Frontend launched (PID: $($frontendRes.ProcessId))" -ForegroundColor DarkGray

Write-Host "`nAll SubTrack services started successfully!" -ForegroundColor Green
Write-Host "- Eureka Dashboard: http://localhost:8761" -ForegroundColor Cyan
Write-Host "- API Gateway:      http://localhost:8080" -ForegroundColor Cyan
Write-Host "- Frontend UI:      http://localhost:5173" -ForegroundColor Cyan
