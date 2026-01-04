Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Generate Keystore untuk Play Store" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "PENTING: Simpan password keystore dengan aman!" -ForegroundColor Yellow
Write-Host "Anda akan membutuhkannya untuk setiap update aplikasi." -ForegroundColor Yellow
Write-Host ""

$keystoreName = "upload-keystore.jks"
$keyAlias = "upload"
$validity = 25000

Write-Host "Konfigurasi:" -ForegroundColor Green
Write-Host "  Keystore file: $keystoreName"
Write-Host "  Key alias: $keyAlias"
Write-Host "  Validity: $validity days (~68 years)"
Write-Host ""

# Check if keystore already exists
if (Test-Path $keystoreName) {
    Write-Host "PERINGATAN: File $keystoreName sudah ada!" -ForegroundColor Red
    $overwrite = Read-Host "Apakah Anda ingin menimpa file yang ada? (y/n)"
    if ($overwrite -ne "y" -and $overwrite -ne "Y") {
        Write-Host "Dibatalkan." -ForegroundColor Yellow
        exit
    }
}

Write-Host ""
Write-Host "Silakan isi informasi berikut:" -ForegroundColor Cyan
Write-Host ""

# Generate keystore
$keytoolArgs = @(
    "-genkey",
    "-v",
    "-keystore", $keystoreName,
    "-keyalg", "RSA",
    "-keysize", "2048",
    "-validity", $validity,
    "-alias", $keyAlias
)

try {
    keytool $keytoolArgs
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host ""
        Write-Host "========================================" -ForegroundColor Green
        Write-Host "Keystore berhasil dibuat!" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Green
        Write-Host ""
        Write-Host "File: $keystoreName" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Langkah selanjutnya:" -ForegroundColor Yellow
        Write-Host "1. Edit file key.properties dan isi password Anda"
        Write-Host "2. Jalankan: flutter build appbundle"
        Write-Host ""
    } else {
        Write-Host ""
        Write-Host "Error: Gagal membuat keystore" -ForegroundColor Red
        Write-Host "Pastikan password minimal 6 karakter!" -ForegroundColor Yellow
    }
} catch {
    Write-Host ""
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Pastikan Java JDK sudah terinstall dan keytool ada di PATH" -ForegroundColor Yellow
}

