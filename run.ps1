# Smart Campus Transport - One-Command Launcher for VS Code Terminal
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "   Starting Smart Campus Transport System" -ForegroundColor Yellow
Write-Host "========================================================" -ForegroundColor Cyan

# 1. Start MySQL if not running
$mysqlProcess = Get-Process mysqld -ErrorAction SilentlyContinue
if (-not $mysqlProcess) {
    Write-Host "[1/3] Starting MySQL..." -ForegroundColor Green
    Start-Process "C:\xampp\mysql\bin\mysqld.exe" -ArgumentList '--defaults-file="C:\xampp\mysql\bin\my.ini"','--standalone' -WindowStyle Hidden
    Start-Sleep -Seconds 3
} else {
    Write-Host "[1/3] MySQL is already running." -ForegroundColor Green
}

# 2. Set Environment Variables
Write-Host "[2/3] Setting Java & Tomcat environment..." -ForegroundColor Green
$env:JAVA_HOME = "C:\Program Files\Eclipse Adoptium\jdk-25.0.3.9-hotspot"
$env:JRE_HOME  = "C:\Program Files\Eclipse Adoptium\jdk-25.0.3.9-hotspot"
$env:CATALINA_HOME = "C:\xampp\tomcat"
$env:CATALINA_BASE = "C:\xampp\tomcat"

# 3. Launch Tomcat
Write-Host "[3/3] Starting Tomcat Server on port 9090..." -ForegroundColor Green
Write-Host ""
Write-Host "--------------------------------------------------------" -ForegroundColor Cyan
Write-Host "  Tomcat is starting! Keep this window open." -ForegroundColor Yellow
Write-Host "  Once you see 'Server startup in XXX ms', open:" -ForegroundColor White
Write-Host "  http://localhost:9090/SmartCampusTransport/login" -ForegroundColor Cyan
Write-Host "--------------------------------------------------------" -ForegroundColor Cyan
Write-Host ""

& "C:\xampp\tomcat\bin\catalina.bat" run
