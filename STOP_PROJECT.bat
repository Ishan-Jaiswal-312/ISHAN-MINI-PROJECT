@echo off
title Smart Campus Transport - Shutdown
color 0C
echo.
echo ========================================================
echo   Stopping Smart Campus Transport Services...
echo ========================================================
echo.

REM Stop Tomcat
set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-25.0.3.9-hotspot"
set "CATALINA_HOME=C:\xampp\tomcat"
set "CATALINA_BASE=C:\xampp\tomcat"
call "C:\xampp\tomcat\bin\shutdown.bat" 2>nul
taskkill /F /IM java.exe 2>nul
echo [1/2] Tomcat stopped.

REM Stop XAMPP MySQL
"C:\xampp\mysql\bin\mysqladmin.exe" -u root shutdown 2>nul
taskkill /F /IM mysqld.exe 2>nul
echo [2/2] MySQL stopped.

echo.
echo All services stopped cleanly.
timeout /t 3
