@echo off
title Smart Campus Transport Server
color 0B
echo ========================================================
echo   Starting Smart Campus Transport System
echo ========================================================

REM 1. Set Java and Tomcat Environment
set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-25.0.3.9-hotspot"
set "JRE_HOME=C:\Program Files\Eclipse Adoptium\jdk-25.0.3.9-hotspot"
set "CATALINA_HOME=C:\xampp\tomcat"
set "CATALINA_BASE=C:\xampp\tomcat"

REM 2. Start MySQL
echo [1/2] Starting MySQL...
start "" /b "C:\xampp\mysql\bin\mysqld.exe" --defaults-file="C:\xampp\mysql\bin\my.ini" --standalone >nul 2>&1

REM 3. Run Tomcat directly in this window
echo [2/2] Starting Tomcat on port 9090...
echo.
echo --------------------------------------------------------
echo   Tomcat is starting! Keep this terminal open.
echo   Once you see "Server startup in ... ms", open:
echo   http://localhost:9090/SmartCampusTransport/login
echo --------------------------------------------------------
echo.

call "C:\xampp\tomcat\bin\catalina.bat" run
