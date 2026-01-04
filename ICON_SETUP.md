# Setup App Icon - Kalkulator Vault

Untuk mengganti icon aplikasi dari logo Flutter default ke logo Kalkulator Vault yang sudah dibuat, ikuti langkah berikut:

## Langkah 1: Convert SVG ke PNG

Anda perlu mengkonversi file `assets/icons/app_icon.svg` menjadi PNG dengan ukuran 1024x1024 piksel.

### Opsi A: Menggunakan Tool Online (Termudah)
1. Buka https://svgtopng.com/ atau https://convertio.co/svg-png/
2. Upload file `assets/icons/app_icon.svg`
3. Set ukuran menjadi 1024x1024
4. Download hasilnya dan simpan sebagai `assets/icons/app_icon.png`

### Opsi B: Menggunakan Inkscape (Command Line)
```bash
inkscape -w 1024 -h 1024 assets/icons/app_icon.svg -o assets/icons/app_icon.png
```

### Opsi C: Menggunakan ImageMagick
```bash
magick convert -background none -resize 1024x1024 assets/icons/app_icon.svg assets/icons/app_icon.png
```

## Langkah 2: Buat Adaptive Icon Foreground (Android)

Untuk Android adaptive icon, buat juga file foreground:
1. Convert `assets/icons/app_icon.svg` menjadi PNG 1024x1024
2. Simpan sebagai `assets/icons/app_icon_foreground.png`
   - Pastikan icon berada di tengah dengan padding sekitar 25%
   - Background harus transparan

## Langkah 3: Generate Icons

Setelah file PNG dibuat, jalankan perintah berikut:

```bash
# Install dependencies
flutter pub get

# Generate icons untuk semua platform
dart run flutter_launcher_icons
```

## Langkah 4: Rebuild Aplikasi

```bash
# Clean build
flutter clean

# Rebuild aplikasi
flutter run
```

## Catatan

- Jika icon belum berubah setelah rebuild, coba:
  1. Uninstall aplikasi dari device/emulator
  2. Jalankan `flutter clean`
  3. Build ulang aplikasi
- Untuk Android: Icon akan otomatis dibuat dalam berbagai ukuran di folder `android/app/src/main/res/`
- Untuk iOS: Icon akan dibuat di `ios/Runner/Assets.xcassets/AppIcon.appiconset/`
- Untuk Web: Icon akan dibuat di `web/icons/`

