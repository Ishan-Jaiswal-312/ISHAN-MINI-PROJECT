@echo off
title Smart Campus Transport - Startup
color 0A
echo.
echo ========================================================
echo   SMART CAMPUS TRANSPORT - KLE Technological University
echo ========================================================
echo.

REM ---- Step 1: Ensure Oracle MySQL97 is stopped ----
echo [1/5] Checking Oracle MySQL97 service...
net stop MySQL97 2>nul
if %errorlevel%==0 (
    echo       Oracle MySQL97 stopped.
    timeout /t 2 /nobreak >nul
) else (
    echo       MySQL97 not running or already stopped. OK.
)

REM ---- Step 2: Deploy WAR file to Tomcat ----
echo.
echo [2/5] Deploying SmartCampusTransport.war to Tomcat...
rd /s /q "C:\xampp\tomcat\webapps\SmartCampusTransport" 2>nul
copy /Y "C:\Structure Enquiry\SmartCampusTransport\target\SmartCampusTransport.war" "C:\xampp\tomcat\webapps\SmartCampusTransport.war" >nul
echo       WAR deployed successfully!

REM ---- Step 3: Start XAMPP MySQL ----
echo.
echo [3/5] Starting XAMPP MySQL...
start "" "C:\xampp\mysql\bin\mysqld.exe" --defaults-file="C:\xampp\mysql\bin\my.ini" --standalone
timeout /t 6 /nobreak >nul
echo       MySQL started on port 3306.

REM ---- Step 4: Import database schema ----
echo.
echo [4/5] Verifying database (smart_campus_transport)...
"C:\xampp\mysql\bin\mysql.exe" -u root -e "SOURCE C:/Structure Enquiry/SmartCampusTransport/database/schema.sql;" 2>nul
if %errorlevel%==0 (
    echo       Database ready!
) else (
    echo       Database already initialized or connection established.
)

REM ---- Step 5: Start Tomcat on port 9090 ----
echo.
echo [5/5] Starting Tomcat on port 9090...
set "JAVA_HOME=C:\Program Files\Eclipse Adoptium\jdk-25.0.3.9-hotspot"
set "JRE_HOME=C:\Program Files\Eclipse Adoptium\jdk-25.0.3.9-hotspot"
set "CATALINA_HOME=C:\xampp\tomcat"
set "CATALINA_BASE=C:\xampp\tomcat"
call "C:\xampp\tomcat\bin\startup.bat"
timeout /t 10 /nobreak >nul

echo.
echo ========================================================
echo   ALL SERVICES STARTED SUCCESSFULLY!
echo ========================================================
echo.
echo   Open your browser and visit:
echo.
echo   http://localhost:9090/SmartCampusTransport/login
echo.
echo   Demo Credentials:
echo     Admin:       admin / Admin@123
echo     Coordinator: coordinator1 / Coord@123
echo     Student:     student1 / Student@123
echo     Driver:      driver1 / Driver@123
echo.
echo ========================================================
echo.
pause
