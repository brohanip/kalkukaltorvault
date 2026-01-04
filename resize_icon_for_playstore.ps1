# Script untuk resize icon ke 512x512 untuk Play Store
# Menggunakan .NET System.Drawing

Add-Type -AssemblyName System.Drawing

$sourceIcon = "assets\icons\app_icon.png"
$outputIcon = "assets\icons\app_icon_512x512.png"

if (-not (Test-Path $sourceIcon)) {
    Write-Host "Error: File $sourceIcon tidak ditemukan!" -ForegroundColor Red
    exit 1
}

Write-Host "Membaca icon dari: $sourceIcon" -ForegroundColor Cyan

try {
    # Load image
    $originalImage = [System.Drawing.Image]::FromFile((Resolve-Path $sourceIcon).Path)
    
    Write-Host "Ukuran asli: $($originalImage.Width)x$($originalImage.Height)" -ForegroundColor Yellow
    
    # Create new 512x512 image
    $newImage = New-Object System.Drawing.Bitmap(512, 512)
    $graphics = [System.Drawing.Graphics]::FromImage($newImage)
    
    # Set high quality
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $graphics.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $graphics.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
    $graphics.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
    
    # Draw resized image
    $graphics.DrawImage($originalImage, 0, 0, 512, 512)
    
    # Save as PNG
    $newImage.Save((Resolve-Path ".").Path + "\" + $outputIcon, [System.Drawing.Imaging.ImageFormat]::Png)
    
    Write-Host ""
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "Icon berhasil di-resize!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "File output: $outputIcon" -ForegroundColor Cyan
    Write-Host "Ukuran: 512x512 px" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Sekarang upload file ini ke Play Console:" -ForegroundColor Yellow
    Write-Host "  Play Console -> Store listing -> Icon aplikasi" -ForegroundColor Yellow
    Write-Host ""
    
    # Cleanup
    $graphics.Dispose()
    $newImage.Dispose()
    $originalImage.Dispose()
    
} catch {
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    Write-Host "Alternatif: Gunakan tool online:" -ForegroundColor Yellow
    Write-Host "  1. Buka https://www.iloveimg.com/resize-image" -ForegroundColor Yellow
    Write-Host "  2. Upload assets/icons/app_icon.png" -ForegroundColor Yellow
    Write-Host "  3. Set ukuran ke 512x512" -ForegroundColor Yellow
    Write-Host "  4. Download dan gunakan untuk upload" -ForegroundColor Yellow
}

