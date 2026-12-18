# run_node.ps1 - PowerShell Runner for Smart Campus Transport Node.js Server
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host "  Smart Campus Transport System (Node.js + Express)" -ForegroundColor Green
Write-Host "  Institution: KLE Technological University" -ForegroundColor Cyan
Write-Host "========================================================" -ForegroundColor Cyan
Write-Host ""

# 1. Check & start MySQL if needed
$mysql = Get-Process -Name mysqld -ErrorAction SilentlyContinue
if ($null -eq $mysql) {
    Write-Host "[1/2] Starting MySQL Server from C:\xampp\mysql\bin\mysqld.exe..." -ForegroundColor Yellow
    Start-Process -FilePath "C:\xampp\mysql\bin\mysqld.exe" -ArgumentList "--defaults-file=C:\xampp\mysql\bin\my.ini", "--standalone" -WindowStyle Hidden
    Start-Sleep -Seconds 2
} else {
    Write-Host "[1/2] MySQL is already active on port 3306." -ForegroundColor Green
}

# 2. Start Node.js Express server
Write-Host "[2/2] Starting Node.js Express Server on port 3000..." -ForegroundColor Yellow
Write-Host ""
Write-Host "--------------------------------------------------------" -ForegroundColor White
Write-Host "  Application URL : http://localhost:3000/" -ForegroundColor Cyan
Write-Host "  Login Page      : http://localhost:3000/login" -ForegroundColor Cyan
Write-Host "  Student Portal  : http://localhost:3000/ (or login as student)" -ForegroundColor Cyan
Write-Host "  Admin Portal    : http://localhost:3000/login?role=admin" -ForegroundColor Cyan
Write-Host "  Driver Console  : http://localhost:3000/login?role=driver" -ForegroundColor Cyan
Write-Host "--------------------------------------------------------" -ForegroundColor White
Write-Host ""
Write-Host "Press Ctrl + C to stop the server at any time." -ForegroundColor Gray
Write-Host ""

node server.js
