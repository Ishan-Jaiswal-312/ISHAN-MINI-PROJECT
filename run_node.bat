@echo off
title Smart Campus Transport - Node.js Server
color 0A
echo ========================================================
echo   Smart Campus Transport System (Node.js + Express)
echo   Institution: KLE Technological University
echo ========================================================
echo.

REM 1. Ensure MySQL is running from XAMPP
echo [1/2] Checking MySQL service...
tasklist /fi "imagename eq mysqld.exe" 2>NUL | find /i /n "mysqld.exe">NUL
if "%ERRORLEVEL%"=="0" (
    echo MySQL is already running on port 3306.
) else (
    echo Starting MySQL from C:\xampp\mysql\bin\mysqld.exe...
    start "" /b "C:\xampp\mysql\bin\mysqld.exe" --defaults-file="C:\xampp\mysql\bin\my.ini" --standalone >nul 2>&1
    timeout /t 2 /nobreak >nul
)

REM 2. Start Node.js Express Application
echo.
echo [2/2] Starting Node.js Express Application on port 3000...
echo.
echo --------------------------------------------------------
echo   Application URL : http://localhost:3000/
echo   Login Page      : http://localhost:3000/login
echo   Student Portal  : http://localhost:3000/
echo   Admin Portal    : http://localhost:3000/login?role=admin
echo   Driver Console  : http://localhost:3000/login?role=driver
echo --------------------------------------------------------
echo.
echo Press Ctrl + C to stop the server at any time.
echo.

node server.js
pause
