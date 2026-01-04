@echo off
echo ========================================
echo Membuat Keystore dengan Password
echo ========================================
echo.
echo Password: Masturbasi@01
echo.
echo Silakan isi informasi berikut saat diminta:
echo - Nama lengkap
echo - Organisasi
echo - Kota, Provinsi
echo - Kode negara (ID untuk Indonesia)
echo.
pause

cd /d "%~dp0"
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 25000 -alias upload -storepass Masturbasi@01 -keypass Masturbasi@01 -dname "CN=Kalkulator Vault, OU=Development, O=My Company, L=Jakarta, ST=DKI Jakarta, C=ID"

if %ERRORLEVEL% EQU 0 (
    echo.
    echo ========================================
    echo Keystore berhasil dibuat!
    echo ========================================
    echo.
    echo File: upload-keystore.jks
    echo Password: Masturbasi@01
    echo.
    echo key.properties sudah dikonfigurasi.
    echo Sekarang jalankan: flutter build appbundle
    echo.
) else (
    echo.
    echo ERROR: Gagal membuat keystore
)

pause

