#!/bin/bash

# Script untuk convert SVG ke PNG menggunakan berbagai tool
# Usage: ./tools/convert_svg_to_png.sh

SVG_FILE="assets/icons/app_icon.svg"
OUTPUT_PNG="assets/icons/app_icon.png"
SIZE=1024

echo "Converting SVG to PNG..."

# Check if Inkscape is available
if command -v inkscape &> /dev/null; then
    echo "Using Inkscape..."
    inkscape -w $SIZE -h $SIZE "$SVG_FILE" -o "$OUTPUT_PNG"
    echo "✓ Icon created: $OUTPUT_PNG"
    exit 0
fi

# Check if ImageMagick is available
if command -v magick &> /dev/null; then
    echo "Using ImageMagick..."
    magick convert -background none -resize "${SIZE}x${SIZE}" "$SVG_FILE" "$OUTPUT_PNG"
    echo "✓ Icon created: $OUTPUT_PNG"
    exit 0
fi

# Check if rsvg-convert is available (librsvg)
if command -v rsvg-convert &> /dev/null; then
    echo "Using rsvg-convert..."
    rsvg-convert -w $SIZE -h $SIZE "$SVG_FILE" > "$OUTPUT_PNG"
    echo "✓ Icon created: $OUTPUT_PNG"
    exit 0
fi

echo "❌ No suitable tool found. Please install one of:"
echo "   - Inkscape: https://inkscape.org/"
echo "   - ImageMagick: https://imagemagick.org/"
echo "   - librsvg (rsvg-convert)"
echo ""
echo "Or use online converter:"
echo "   1. Go to https://svgtopng.com/"
echo "   2. Upload $SVG_FILE"
echo "   3. Set size to ${SIZE}x${SIZE}"
echo "   4. Download and save as $OUTPUT_PNG"

