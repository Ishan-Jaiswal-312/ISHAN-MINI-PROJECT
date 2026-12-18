# Smart Campus Transport - Stop Script
Write-Host "Stopping Smart Campus Transport..." -ForegroundColor Yellow

# Stop Tomcat Java process
$java = Get-Process java -ErrorAction SilentlyContinue
if ($java) {
    Stop-Process -Name java -Force -ErrorAction SilentlyContinue
    Write-Host "[1/2] Tomcat stopped." -ForegroundColor Green
} else {
    Write-Host "[1/2] Tomcat was not running." -ForegroundColor Gray
}

# Stop XAMPP MySQL
& "C:\xampp\mysql\bin\mysqladmin.exe" -u root shutdown 2>$null
$mysql = Get-Process mysqld -ErrorAction SilentlyContinue
if ($mysql) {
    Stop-Process -Name mysqld -Force -ErrorAction SilentlyContinue
}
Write-Host "[2/2] MySQL stopped." -ForegroundColor Green

Write-Host "`nAll services stopped." -ForegroundColor Cyan
