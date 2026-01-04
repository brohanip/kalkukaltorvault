# PowerShell script untuk convert SVG ke PNG di Windows
# Usage: .\tools\convert_svg_to_png.ps1

$svgFile = "assets\icons\app_icon.svg"
$outputPng = "assets\icons\app_icon.png"
$size = 1024

Write-Host "Converting SVG to PNG..." -ForegroundColor Cyan

# Check if Inkscape is available
$inkscape = Get-Command inkscape -ErrorAction SilentlyContinue
if ($inkscape) {
    Write-Host "Using Inkscape..." -ForegroundColor Green
    & inkscape -w $size -h $size $svgFile -o $outputPng
    if (Test-Path $outputPng) {
        Write-Host "✓ Icon created: $outputPng" -ForegroundColor Green
        exit 0
    }
}

# Check if ImageMagick is available
$magick = Get-Command magick -ErrorAction SilentlyContinue
if ($magick) {
    Write-Host "Using ImageMagick..." -ForegroundColor Green
    & magick convert -background none -resize "${size}x${size}" $svgFile $outputPng
    if (Test-Path $outputPng) {
        Write-Host "✓ Icon created: $outputPng" -ForegroundColor Green
        exit 0
    }
}

Write-Host "❌ No suitable tool found. Please install one of:" -ForegroundColor Red
Write-Host "   - Inkscape: https://inkscape.org/release/" -ForegroundColor Yellow
Write-Host "   - ImageMagick: https://imagemagick.org/script/download.php#windows" -ForegroundColor Yellow
Write-Host ""
Write-Host "Or use online converter:" -ForegroundColor Cyan
Write-Host "   1. Go to https://svgtopng.com/" -ForegroundColor White
Write-Host "   2. Upload $svgFile" -ForegroundColor White
Write-Host "   3. Set size to ${size}x${size}" -ForegroundColor White
Write-Host "   4. Download and save as $outputPng" -ForegroundColor White

