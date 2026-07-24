@echo off
rem Net Central
rem Copyright (c) 2026 John Rokicki KC1VMZ
rem 
rem This program is free software: you can redistribute it and/or modify
rem it under the terms of the GNU General Public License as published by
rem the Free Software Foundation, either version 3 of the License, or
rem (at your option) any later version.
rem 
rem This program is distributed in the hope that it will be useful,
rem but WITHOUT ANY WARRANTY; without even the implied warranty of
rem MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
rem GNU General Public License for more details.
rem 
rem You should have received a copy of the GNU General Public License
rem along with this program.  If not, see <https://www.gnu.org/licenses/>.
rem
rem http://www.kc1vmz.com
rem 

setlocal enabledelayedexpansion

echo Welcome to the Net Central installer for Microsoft Windows.
echo Copyright (c) 2026 John Rokicki KC1VMZ - Licensed under GPL v3
echo https://www.kc1vmz.com
echo.
echo Please note, passwords will be requested and shown in plain text on the screen during data entry.
echo.
echo This installer expects pre-requisite software to be installed - Java 17+, Node.JS and optionally MySql 8.4+.
echo Please install these pre-requisites prior to installation.
echo Java can be found at https://www.java.com/en/download/manual.jsp
echo Node.JS can be found at https://nodejs.org/en/download
echo MySQL can be found at https://www.mysql.com/downloads/ 
echo.
pause
SET NC_INSTALL_DIR=%USERPROFILE%\netcentral
SET NC_DB_NAME=netcentral
SET NC_DB_USER=netcentral
SET NC_DB_PASS=netcentral
SET NC_DB_HOST=localhost
SET NC_DB_PORT=3306
SET NC_OSMPC_DB_NAME=netcentral_osmproxycache
SET NC_OSMPC_DB_USER=netcentral_osmproxycache
SET NC_OSMPC_DB_PASS=netcentral_osmproxycache
SET NC_OSMPC_DB_HOST=localhost
SET NC_OSMPC_DB_PORT=3306
SET NC_SVC_USER=serviceAccount
SET NC_SVC_PASS=serviceAccountPassword
SET NC_DEVMODE=N
SET NC_BUILD_SRC=N
SET NC_TEMP_DIR=%TEMP%\netcentral
SET NC_OSMPC_TEMP_DIR=%TEMP%\netcentral
SET NC_DB_FILE=%NC_OSMPC_TEMP_DIR%\db
SET NC_TR_APRSIS=Y
SET NC_TR_APRSIS_QUERY=r/42.222/-71.57/500
SET NC_VERSION=1.0.28
SET NC_DB_CREATE=Y
SET NC_DB_H2=N
SET NC_JAVA_INSTALL=N
SET NC_INSTALL_SERVICES=Y
SET NC_TR_APRSIS_PASSCODE=
SET NC_TR_KENWOOD=N
SET NC_TR_KENWOOD_PORT=
SET NC_TR_KENWOOD_BAUD=
SET NC_TR_KISS=N
SET NC_TR_KISS_HOST=
SET NC_TR_KISS_PORT=
SET NC_TR_KISS_BAUD=
SET NC_TR_KISS_CMD1=
SET NC_TR_KISS_CMD2=
SET NC_TR_KISS_DIGI_PATH=WIDE2-1,WIDE1-1

REM Prompt the user for input
SET /P "NC_VERSION=What version of Net Central? (Default: 1.0.28): "
SET /P "NC_INSTALL_DIR=Where should Net Central be installed? (Default: %NC_INSTALL_DIR%): "
SET /P "NC_TEMP_DIR=Where should Net Central temp space be located? (Default: %NC_TEMP_DIR%): "
SET /P "NC_DB_H2=Do you want to use a local low-performance database (y/N)?: "

if "%NC_DB_H2%" == "y" (
    SET NC_DB_H2=Y
)
if "%NC_DB_H2%" == "Y" (
    SET /P "NC_DB_FILE=Where should Net Central database file be located? (Default: %NC_DB_FILE%): "
) ELSE (
    SET /P "NC_OSMPC_TEMP_DIR=Where should Net Central OSM Proxy Cache temp space be located? (Default: %NC_OSMPC_TEMP_DIR%): "
    SET /P "NC_DB_CREATE=Use locally-installed MySQL (Y/n)?: "

    if "!NC_DB_CREATE!" == "n" (
        SET "NC_DB_CREATE=N"
    )
    if "!NC_DB_CREATE!" == "N" (
        rem Windows and nested variable updates not working
        SET /P "NC_DB_HOST=Net Central database host address?: "
        SET /P "NC_OSMPC_DB_HOST=Net Central OSM proxy cache database host address?: "
    )

    SET /P "NC_DB_PORT=Net Central database port number? (Default: %NC_DB_PORT%): "
    SET /P "NC_DB_NAME=Net Central database name? (Default: %NC_DB_NAME%): "
    SET /P "NC_OSMPC_DB_PORT=Net Central OSM proxy cache database port number? (Default: %NC_OSMPC_DB_PORT%): "
    SET /P "NC_OSMPC_DB_NAME=Net Central OSM Proxy Cache database name? (Default: %NC_OSMPC_DB_NAME%): "
)

SET /P "NC_DB_USER=Net Central database username? (Default: %NC_DB_USER%): "
SET /P "NC_DB_PASS=Net Central database password?: "
if "%NC_DB_H2%" == "N" (
    SET /P "NC_OSMPC_DB_USER=Net Central OSM Proxy Cache database username? (Default: %NC_OSMPC_DB_USER%): "
    SET /P "NC_OSMPC_DB_PASS=Net Central OSM Proxy Cache database password?: "
)
SET /P "NC_SVC_USER=Net Central service account username? (Default: %NC_SVC_USER%): "
SET /P "NC_SVC_PASS=Net Central service account password?: "
SET /P "NC_CALLSIGN=What is your callsign?: "

SET NC_SRC_URL=https://github.com/kc1vmz/netcentral/archive/refs/tags/v%NC_VERSION%.zip

SET NETCENTRAL_APRS_CALLSIGN=%NC_CALLSIGN%
SET NETCENTRAL_SERVER_TEMP_DIR=%NC_TEMP_DIR%
SET NETCENTRAL_OSMPC_TEMP_DIR=%NC_OSMPC_TEMP_DIR%
SET NETCENTRAL_SERVER_USERNAME=%NC_SVC_USER%
SET NETCENTRAL_SERVER_PASSWORD=%NC_SVC_PASS%

if "%NC_DB_H2%" == "Y" (
    SET NETCENTRAL_SERVER_SQLITE_FILE=%NC_DB_FILE%
    SET NETCENTRAL_SERVER_SQLITE_USERNAME=%NC_DB_USER%
    SET NETCENTRAL_SERVER_SQLITE_PASSWORD=%NC_DB_PASS%
    SET NETCENTRAL_SERVER_MYSQL_DBNAME=
    SET NETCENTRAL_SERVER_MYSQL_USERNAME=
    SET NETCENTRAL_SERVER_MYSQL_PASSWORD=
    SET NETCENTRAL_SERVER_MYSQL_PORT=
    SET NETCENTRAL_SERVER_MYSQL_HOST=
    SET NETCENTRAL_OSMPC_MYSQL_DBNAME=
    SET NETCENTRAL_OSMPC_MYSQL_USERNAME=
    SET NETCENTRAL_OSMPC_MYSQL_PASSWORD=
    SET NETCENTRAL_OSMPC_MYSQL_PORT=
    SET NETCENTRAL_OSMPC_MYSQL_HOST=
) 

if "%NC_DB_H2%" == "N" (
    SET NETCENTRAL_SERVER_SQLITE_FILE=
    SET NETCENTRAL_SERVER_SQLITE_USERNAME=
    SET NETCENTRAL_SERVER_SQLITE_PASSWORD=
    SET NETCENTRAL_SERVER_MYSQL_DBNAME=%NC_DB_NAME%
    SET NETCENTRAL_SERVER_MYSQL_USERNAME=%NC_DB_USER%
    SET NETCENTRAL_SERVER_MYSQL_PASSWORD=%NC_DB_PASS%
    SET NETCENTRAL_SERVER_MYSQL_PORT=%NC_DB_PORT%
    SET NETCENTRAL_SERVER_MYSQL_HOST=%NC_DB_HOST%
    SET NETCENTRAL_OSMPC_MYSQL_DBNAME=%NC_OSMPC_DB_NAME%
    SET NETCENTRAL_OSMPC_MYSQL_USERNAME=%NC_OSMPC_DB_USER%
    SET NETCENTRAL_OSMPC_MYSQL_PASSWORD=%NC_OSMPC_DB_PASS%
    SET NETCENTRAL_OSMPC_MYSQL_PORT=%NC_OSMPC_DB_PORT%
    SET NETCENTRAL_OSMPC_MYSQL_HOST=%NC_OSMPC_DB_HOST%
)
pushd .

SET /P "NC_TR_APRSIS=Connect to APRS-IS (Y/n)?: "
if "%NC_TR_APRSIS%" == "y" (
    SET NC_TR_APRSIS=Y
)

if "%NC_TR_APRSIS%" == "Y" (
    echo For more information about APRS-IS queries see https://www.aprs-is.net/javAPRSFilter.aspx .
    SET /P "NC_TR_APRSIS_QUERY=APRS-IS query to use? (Default: %NC_TR_APRSIS_QUERY%): "
    SET /P "NC_TR_APRSIS_PASSCODE=APRS-IS passcode?: "
)
SET NETCENTRAL_TRANS_APRSIS_PASSCODE=%NC_TR_APRSIS_PASSCODE%
SET NETCENTRAL_TRANS_APRSIS_CALLSIGN=%NC_CALLSIGN%
SET NETCENTRAL_TRANS_APRSIS_QUERY=%NC_TR_APRSIS_QUERY%

SET /P "NC_TR_KENWOOD=Connect to native Kenwood (y/N)?: "
if "%NC_TR_KENWOOD%" == "y" (
    SET NC_TR_KENWOOD=Y
)
if "%NC_TR_KENWOOD%" == "Y" (
    SET /P "NC_TR_KENWOOD_PORT=Serial port to use?: "
    SET /P "NC_TR_KENWOOD_BAUD=Baud rate?: "
)
SET NETCENTRAL_TRANS_KENWOOD_TNC_PORT=%NC_TR_KENWOOD_PORT%
SET NETCENTRAL_TRANS_KENWOOD_TNC_BAUD=%NC_TR_KENWOOD_BAUD%

SET /P "NC_TR_KISS=Connect to KISS-enabled radio (y/N)?: "
if "%NC_TR_KISS%" == "y" (
    SET NC_TR_KISS=Y
)
if "%NC_TR_KISS%" == "Y" (
    SET /P "NC_TR_KISS_HOST=Hostname (if using TCP/IP port)?: "
    SET /P "NC_TR_KISS_PORT=Port to use?: "
    SET /P "NC_TR_KISS_BAUD=Baud rate (if using serial port)?: "
    SET /P "NC_TR_KISS_CMD1=Init command 1 (optional)?: "
    SET /P "NC_TR_KISS_CMD2=Init command 2 (optional)?: "
    SET /P "NC_TR_KISS_DIGI_PATH=Digipeater path?: "
)
SET NETCENTRAL_TRANS_KISS_TNC_HOST=%NC_TR_KISS_HOST%
SET NETCENTRAL_TRANS_KISS_TNC_PORT=%NC_TR_KISS_PORT%
SET NETCENTRAL_TRANS_KISS_TNC_BAUD=%NC_TR_KISS_BAUD%
SET NETCENTRAL_TRANS_KISS_TNC_INIT1=%NC_TR_KISS_CMD1%
SET NETCENTRAL_TRANS_KISS_TNC_INIT2=%NC_TR_KISS_CMD2%
SET NETCENTRAL_TRANS_KISS_DIGI_PATH=%NC_TR_KISS_DIGI_PATH%

echo Checking for pre-requisite - Java 17
rem Step 1: Check if Java is installed at all
where java >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Java is not installed or not added to your system PATH.
    goto done
)
rem Step 2: Extract the major version number
rem This runs 'java -version', grabs the first line, and parses the version string.
for /f "tokens=3" %%g in ('java -version 2^>^&1 ^| findstr /i "version"') do (
    set "java_version=%%g"
)
rem Remove surrounding quotes from the version string (e.g., "17.0.1" -> 17.0.1)
set "java_version=%java_version:"=%"
rem Extract the main major version number before the first dot
for /f "delims=." %%v in ("!java_version!") do (
    set "major_version=%%v"
)
rem Handle legacy naming convention (e.g., Java 8 outputs "1.8", so major is 1)
if "!major_version!"=="1" (
    for /f "tokens=2 delims=." %%v in ("!java_version!") do (
        set "major_version=%%v"
    )
)
rem Step 3: Validate if version is 17 or greater
if !major_version! lss 17 (
    echo [ERROR] Java version is too old. Required: 17 or greater.
    goto done
)

if "%NC_DB_H2%" == "N" (
    if "%NC_DB_CREATE%" == "Y" (
        rem using MySQL locally - check if present
        echo Checking for pre-requisite - MySQL
        rem Method 1: Check Windows Registry
        reg query "HKLM\SOFTWARE\MySQL AB" >nul 2>&1
        if %errorlevel% equ 0 (
            echo MySQL detected in the Windows Registry.
            goto successMySQL
        )
        rem Method 2: Check for MySQL Windows Service
        sc query type= service state= all | findstr /i "MySQL" >nul 2>&1
        if %errorlevel% equ 0 (
            echo MySQL service detected on this system.
            goto successMySQL
        )
        rem Method 3: Check default installation paths
        if exist "%ProgramFiles%\MySQL" (
            echo MySQL directory found in Program Files.
            goto successMySQL
        )
        if exist "%ProgramFiles(x86)%\MySQL" (
            echo MySQL directory found in Program Files x86.
            goto successMySQL
        )
        rem If all checks fail
        echo [ERROR] MySQL does not appear to be installed.
        goto done
    )
)

:successMySQL

echo Checking for pre-requisite - NodeJS/NPM
call node -v >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Node.js does not appear to be installed.
    goto done
)
call npm -v >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] NPM does not appear to be installed.
    goto done
)

echo Starting installation

echo Creating directories
mkdir %NC_INSTALL_DIR%
mkdir %NC_INSTALL_DIR%\ui

mkdir %NC_TEMP_DIR%
mkdir %NC_TEMP_DIR%\logs
mkdir %NC_TEMP_DIR%\reports
mkdir %NC_TEMP_DIR%\src

echo Creating database and initial database user
SET NC_SQL_INIT="create schema %NC_DB_NAME%;create user '%NC_DB_USER%'@'localhost' IDENTIFIED BY '%NC_DB_PASS%'; grant all privileges on %NC_DB_NAME%.* to '%NC_DB_USER%'@'localhost';flush privileges;"
SET NC_OSMPC_SQL_INIT="create schema %NC_OSMPC_DB_NAME%;create user '%NC_OSMPC_DB_USER%'@'localhost' IDENTIFIED BY '%NC_OSMPC_DB_PASS%'; grant all privileges on %NC_OSMPC_DB_NAME%.* to '%NC_OSMPC_DB_USER%'@'localhost';flush privileges;"

cd %NC_INSTALL_DIR%

echo Downloading built components for version %NC_VERSION% from Github
SET NC_SRC_URL_ROOT=https://github.com/kc1vmz/netcentral/releases/download/v%NC_VERSION%

curl -L -o netcentral-server-%NC_VERSION%.jar %NC_SRC_URL_ROOT%\netcentral-server-%NC_VERSION%.jar
curl -L -o osm-proxy-cache-%NC_VERSION%.jar %NC_SRC_URL_ROOT%\osm-proxy-cache-%NC_VERSION%.jar
curl -L -o netcentral-ui.zip %NC_SRC_URL_ROOT%\netcentral-ui-%NC_VERSION%.zip
curl -L -o transceiver-aprsis-%NC_VERSION%.jar %NC_SRC_URL_ROOT%\transceiver-aprsis-%NC_VERSION%.jar
curl -L -o transceiver-kenwood-%NC_VERSION%.jar %NC_SRC_URL_ROOT%\transceiver-kenwood-%NC_VERSION%.jar
curl -L -o transceiver-kiss-%NC_VERSION%.jar %NC_SRC_URL_ROOT%\transceiver-kiss-%NC_VERSION%.jar
SET NC_SRC_URL_ROOT=

echo Extracting Web UI
cd ui
tar -xf ..\netcentral-ui.zip
cd ..
del netcentral-ui.zip

echo Installing web UI and dependencies via NPM
cd ui
call npm install
cd ..

echo Creating startup script
echo @ECHO OFF>> netcentral_start.bat
echo pushd .>> netcentral_start.bat
echo cd %NC_INSTALL_DIR%>> netcentral_start.bat
echo REM Set Environment Variables>> netcentral_start.bat
echo SET NETCENTRAL_APRS_CALLSIGN=%NETCENTRAL_APRS_CALLSIGN%>> netcentral_start.bat
echo SET NETCENTRAL_SERVER_TEMP_DIR=%NETCENTRAL_SERVER_TEMP_DIR%>> netcentral_start.bat
echo SET NETCENTRAL_OSMPC_TEMP_DIR=%NETCENTRAL_OSMPC_TEMP_DIR%>> netcentral_start.bat
echo SET NETCENTRAL_SERVER_USERNAME=%NETCENTRAL_SERVER_USERNAME%>> netcentral_start.bat
echo SET NETCENTRAL_SERVER_PASSWORD=%NETCENTRAL_SERVER_PASSWORD%>> netcentral_start.bat
echo SET NETCENTRAL_SERVER_MYSQL_USERNAME=%NETCENTRAL_SERVER_MYSQL_USERNAME%>> netcentral_start.bat
echo SET NETCENTRAL_SERVER_MYSQL_PASSWORD=%NETCENTRAL_SERVER_MYSQL_PASSWORD%>> netcentral_start.bat
echo SET NETCENTRAL_SERVER_MYSQL_DBNAME=%NETCENTRAL_SERVER_MYSQL_DBNAME%>> netcentral_start.bat
echo SET NETCENTRAL_SERVER_MYSQL_PORT=%NETCENTRAL_SERVER_MYSQL_PORT%>> netcentral_start.bat
echo SET NETCENTRAL_SERVER_MYSQL_HOST=%NETCENTRAL_SERVER_MYSQL_HOST%>> netcentral_start.bat
echo SET NETCENTRAL_SERVER_SQLITE_FILE=%NETCENTRAL_SERVER_SQLITE_FILE%>> netcentral_start.bat
echo SET NETCENTRAL_SERVER_SQLITE_USERNAME=%NETCENTRAL_SERVER_SQLITE_USERNAME%>> netcentral_start.bat
echo SET NETCENTRAL_SERVER_SQLITE_PASSWORD=%NETCENTRAL_SERVER_SQLITE_PASSWORD%>> netcentral_start.bat
echo SET NETCENTRAL_OSMPC_MYSQL_USERNAME=%NETCENTRAL_OSMPC_MYSQL_USERNAME%>> netcentral_start.bat
echo SET NETCENTRAL_OSMPC_MYSQL_PASSWORD=%NETCENTRAL_OSMPC_MYSQL_PASSWORD%>> netcentral_start.bat
echo SET NETCENTRAL_OSMPC_MYSQL_DBNAME=%NETCENTRAL_OSMPC_MYSQL_DBNAME%>> netcentral_start.bat
echo SET NETCENTRAL_OSMPC_MYSQL_PORT=%NETCENTRAL_OSMPC_MYSQL_PORT%>> netcentral_start.bat
echo SET NETCENTRAL_OSMPC_MYSQL_HOST=%NETCENTRAL_OSMPC_MYSQL_HOST%>> netcentral_start.bat

if "%NC_TR_APRSIS%" == "Y" (
    echo SET NETCENTRAL_TRANS_APRSIS_PASSCODE=%NETCENTRAL_TRANS_APRSIS_PASSCODE%>> netcentral_start.bat
    echo SET NETCENTRAL_TRANS_APRSIS_CALLSIGN=%NETCENTRAL_TRANS_APRSIS_CALLSIGN%>> netcentral_start.bat
    echo SET NETCENTRAL_TRANS_APRSIS_QUERY=%NETCENTRAL_TRANS_APRSIS_QUERY%>> netcentral_start.bat
)
if "%NC_TR_KENWOOD%" == "Y" (
    echo SET NETCENTRAL_TRANS_KENWOOD_TNC_PORT=%NETCENTRAL_TRANS_KENWOOD_TNC_PORT%>> netcentral_start.bat
    echo SET NETCENTRAL_TRANS_KENWOOD_TNC_BAUD=%NETCENTRAL_TRANS_KENWOOD_TNC_BAUD%>> netcentral_start.bat
)

if "%NC_TR_KISS%" == "Y" (
    echo SET NETCENTRAL_TRANS_KISS_TNC_HOST=%NETCENTRAL_TRANS_KISS_TNC_HOST%>> netcentral_start.bat
    echo SET NETCENTRAL_TRANS_KISS_TNC_PORT=%NETCENTRAL_TRANS_KISS_TNC_PORT%>> netcentral_start.bat
    echo SET NETCENTRAL_TRANS_KISS_TNC_BAUD=%NETCENTRAL_TRANS_KISS_TNC_BAUD%>> netcentral_start.bat
    echo SET NETCENTRAL_TRANS_KISS_TNC_INIT1=%NETCENTRAL_TRANS_KISS_TNC_INIT1%>> netcentral_start.bat
    echo SET NETCENTRAL_TRANS_KISS_TNC_INIT2=%NETCENTRAL_TRANS_KISS_TNC_INIT2%>> netcentral_start.bat
    echo SET NETCENTRAL_TRANS_KISS_DIGI_PATH=%NETCENTRAL_TRANS_KISS_DIGI_PATH%>> netcentral_start.bat
)
if "%NC_DB_H2%" == "Y" (
    rem no OSM cache
    echo SET VITE_APP_MAP_SERVER_URL=https://tile.openstreetmap.org/{z}/{x}/{y}.png>> netcentral_start.bat
)

echo REM Start Processes>> netcentral_start.bat
if "%NC_DB_H2%" == "Y" (
    echo start java -Dmicronaut.environments=h2 -jar netcentral-server-%NC_VERSION%.jar>> netcentral_start.bat
) ELSE (
    echo start java -jar osm-proxy-cache-%NC_VERSION%.jar>> netcentral_start.bat
    echo start java -Dmicronaut.environments=mysql -jar netcentral-server-%NC_VERSION%.jar>> netcentral_start.bat
)
if "%NC_TR_APRSIS%" == "Y" (
    echo start java -jar transceiver-aprsis-%NC_VERSION%.jar>> netcentral_start.bat
)
if "%NC_TR_KENWOOD%" == "Y" (
    echo start java -jar transceiver-kenwood-%NC_VERSION%.jar>> netcentral_start.bat
)
if "%NC_TR_KISS%" == "Y" (
    echo start java -jar transceiver-kiss-%NC_VERSION%.jar>> netcentral_start.bat
)
echo cd ui>> netcentral_start.bat
echo start npm run dev>> netcentral_start.bat
echo echo Net Central processes started>> netcentral_start.bat
echo popd>> netcentral_start.bat

echo Finishing up
popd

SET NC_INSTALL_DIR=
SET NC_DB_NAME=
SET NC_DB_USER=
SET NC_DB_PASS=
SET NC_OSMPC_DB_NAME=
SET NC_OSMPC_DB_USER=
SET NC_OSMPC_DB_PASS=
SET NC_SVC_USER=
SET NC_SVC_PASS=
SET NC_DEVMODE=
SET NC_BUILD_SRC=
SET NC_TEMP_DIR=
SET NC_TR_APRSIS=
SET NC_TR_APRSIS_QUERY=
SET NC_TR_APRSIS_PASSCODE=
SET NC_VERSION=
SET NC_DB_CREATE=
SET NC_JAVA_INSTALL=
SET NC_INSTALL_SERVICES=
SET NC_DB_HOST=
SET NC_DB_PORT=
SET NC_OSMPC_DB_HOST=
SET NC_OSMPC_DB_PORT=
SET NC_TEMP_DIR=
SET NC_OSMPC_TEMP_DIR=
SET NC_NODE_LOCATION=
SET NC_DB_H2=
SET NC_DB_FILE=
SET NC_START_SERVICES=
SET NC_TR_KENWOOD=
SET NC_TR_KENWOOD_PORT=
SET NC_TR_KENWOOD_BAUD=
SET NC_TR_KISS=
SET NC_TR_KISS_HOST=
SET NC_TR_KISS_PORT=
SET NC_TR_KISS_BAUD=
SET NC_TR_KISS_CMD1=
SET NC_TR_KISS_CMD2=
SET NC_TR_KISS_DIGI_PATH=

echo.
echo Installation complete.
echo.
echo Run the following SQL scripts on MySQL to complete database configuration (prior to starting Net Central):
echo %NC_SQL_INIT%
echo %NC_OSMPC_SQL_INIT%

echo.
echo Run 'netcentral_start.bat' to start all Net Central processes.
exit /b 0

:done
exit /b 1