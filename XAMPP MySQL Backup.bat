:: --- MOTE START ---

@echo off
setlocal enabledelayedexpansion

:: --- CONFIGURATION ---
set USER=root
set PASSWORD=

:: --- GUI XAMPP PICKER ---
echo Select your XAMPP installation folder (e.g., C:\xampp)...
set "psXampp="(new-object -com 'Shell.Application').BrowseForFolder(0,'Select your XAMPP Installation Folder',0,0).Self.Path""
for /f "usebackq delims=" %%I in (`powershell %psXampp%`) do set "XAMPP_ROOT=%%I"

if "%XAMPP_ROOT%"=="" (
    echo No XAMPP folder selected. Exiting...
    pause
    exit /b
)

:: Set the MySQL bin path based on selection
set "MYSQL_BIN=%XAMPP_ROOT%\mysql\bin"

:: Verify the path exists
if not exist "%MYSQL_BIN%\mysql.exe" (
    echo [ERROR] Could not find mysql.exe in %MYSQL_BIN%
    echo Please ensure you selected the correct XAMPP root folder.
    pause
    exit /b
)

:: --- GUI BACKUP FOLDER PICKER ---
echo Select the base folder where you want to store your backups...
set "psBackup="(new-object -com 'Shell.Application').BrowseForFolder(0,'Please select a folder to save your MySQL backups',0,0).Self.Path""

for /f "usebackq delims=" %%I in (`powershell %psBackup%`) do set "BASE_BACKUP_DIR=%%I"

if "%BASE_BACKUP_DIR%"=="" (
    echo No backup folder selected. Exiting...
    pause
    exit /b
)

:: --- DATE GENERATION ---
for /f "tokens=2 delims==" %%I in ('wmic os get localdatetime /value') do set dt=%%I
set DATE_STAMP=%dt:~0,4%-%dt:~4,2%-%dt:~6,2%

:: Create the dated subfolder inside the chosen path
set "TODAY_DIR=%BASE_BACKUP_DIR%\%DATE_STAMP%"

if not exist "%TODAY_DIR%" (
    mkdir "%TODAY_DIR%"
)

:: --- DATABASE LOGIC ---
echo.
echo XAMPP Bin:    %MYSQL_BIN%
echo Target Folder: %TODAY_DIR%
echo Getting databases...

:: Run the query to get database names
"%MYSQL_BIN%\mysql.exe" -u%USER% -e "SHOW DATABASES;" > dblist.txt

for /f "skip=1" %%A in (dblist.txt) do (
    set DB=%%A
    set "skip="
    
    :: Filter system databases
    if /I "!DB!"=="information_schema" set skip=1
    if /I "!DB!"=="performance_schema" set skip=1
    if /I "!DB!"=="mysql" set skip=1
    if /I "!DB!"=="phpmyadmin" set skip=1
    if /I "!DB!"=="sys" set skip=1

    if not defined skip (
        echo Backing up !DB! ...
        "%MYSQL_BIN%\mysqldump.exe" -u%USER% !DB! > "%TODAY_DIR%\!DB!.sql"
    )
)

del dblist.txt
echo.
echo Backup completed successfully! 
echo Location: %TODAY_DIR%
pause