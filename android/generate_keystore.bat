@echo off
echo ========================================
echo Generate Keystore for Play Store Upload
echo ========================================
echo.
echo This script will generate a keystore file for signing your Android app.
echo.
echo IMPORTANT: Keep this keystore file and password safe!
echo You will need it for all future app updates.
echo.
pause

set /p KEYSTORE_NAME="Enter keystore filename (default: upload-keystore.jks): "
if "%KEYSTORE_NAME%"=="" set KEYSTORE_NAME=upload-keystore.jks

set /p KEY_ALIAS="Enter key alias (default: upload): "
if "%KEY_ALIAS%"=="" set KEY_ALIAS=upload

set /p VALIDITY="Enter validity in years (default: 25): "
if "%VALIDITY%"=="" set VALIDITY=25

echo.
echo Generating keystore...
keytool -genkey -v -keystore %KEYSTORE_NAME% -alias %KEY_ALIAS% -keyalg RSA -keysize 2048 -validity %VALIDITY%000

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo Keystore generated successfully!
    echo ========================================
    echo.
    echo Next steps:
    echo 1. Update android/key.properties with your keystore information
    echo 2. Move %KEYSTORE_NAME% to android/ directory
    echo 3. Run: flutter build appbundle
    echo.
) else (
    echo.
    echo ERROR: Failed to generate keystore
    echo Make sure Java JDK is installed and keytool is in your PATH
)

pause

