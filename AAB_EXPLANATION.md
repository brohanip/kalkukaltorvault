# Penjelasan Android App Bundle (AAB)

## Apa itu AAB?

**AAB (Android App Bundle)** adalah format file yang digunakan untuk mengupload aplikasi ke Google Play Store. File ini **BUKAN** file yang bisa langsung diinstall ke device seperti APK.

## Perbedaan AAB vs APK

| AAB (App Bundle) | APK (Application Package) |
|-------------------|---------------------------|
| ✅ Format untuk upload ke Play Store | ✅ File yang bisa langsung diinstall |
| ✅ Play Store akan generate APK sesuai device | ✅ Langsung bisa diinstall |
| ✅ Ukuran lebih kecil (optimized) | ✅ Ukuran lebih besar |
| ✅ Play Store otomatis optimize untuk tiap device | ❌ Satu ukuran untuk semua device |

## Isi File AAB

File AAB sebenarnya adalah **file ZIP** yang berisi:

### 1. **Base Module** (base/)
   - Kode aplikasi utama
   - Resources (gambar, string, dll)
   - Native libraries (.so files)
   - DEX files (kode Java/Kotlin yang dikompilasi)

### 2. **Module Configuration** (BundleConfig.pb)
   - Konfigurasi bundle
   - Metadata aplikasi
   - Dependencies

### 3. **Native Libraries** (lib/)
   - Library untuk berbagai arsitektur CPU (armeabi-v7a, arm64-v8a, x86, x86_64)
   - Setiap device hanya download yang dibutuhkan

### 4. **Resources** (res/)
   - Gambar, layout, string resources
   - Bisa dioptimize per density/ukuran layar

### 5. **Assets** (assets/)
   - File-file tambahan aplikasi
   - Flutter assets

### 6. **Manifest** (manifest/)
   - AndroidManifest.xml
   - Konfigurasi aplikasi

## Struktur File AAB

```
app-release.aab (file ZIP)
├── base/
│   ├── manifest/
│   │   └── AndroidManifest.xml
│   ├── dex/
│   │   └── classes.dex
│   ├── lib/
│   │   ├── armeabi-v7a/
│   │   ├── arm64-v8a/
│   │   ├── x86/
│   │   └── x86_64/
│   ├── res/
│   │   ├── drawable/
│   │   ├── layout/
│   │   └── values/
│   └── assets/
│       └── flutter_assets/
├── BundleConfig.pb
└── META-INF/
    └── MANIFEST.MF (signature)
```

## Cara Melihat Isi AAB

File AAB adalah file ZIP, jadi bisa dibuka dengan:

1. **Rename extension** dari `.aab` ke `.zip`
2. **Extract** dengan WinRAR, 7-Zip, atau tool ZIP lainnya
3. **Lihat struktur** file di dalamnya

**Contoh di Windows:**
```powershell
# Rename file
Rename-Item app-release.aab app-release.zip

# Extract
Expand-Archive app-release.zip -DestinationPath aab_contents
```

## Mengapa Play Store Pakai AAB?

1. **Ukuran Lebih Kecil**
   - User hanya download yang dibutuhkan device mereka
   - Contoh: Device 32-bit tidak perlu download library 64-bit

2. **Dynamic Delivery**
   - Play Store generate APK sesuai kebutuhan device
   - Optimize resources per density layar

3. **Faster Downloads**
   - User download lebih cepat karena ukuran lebih kecil

4. **Better Optimization**
   - Play Store bisa optimize lebih baik untuk tiap device

## Lokasi File AAB Setelah Build

Setelah menjalankan `flutter build appbundle`, file akan ada di:

```
build/app/outputs/bundle/release/app-release.aab
```

## Cara Upload ke Play Store

1. Buka [Google Play Console](https://play.google.com/console)
2. Pilih aplikasi Anda
3. Masuk ke **Production** → **Create new release**
4. Upload file `app-release.aab`
5. Play Store akan otomatis:
   - Verify signature
   - Generate APK untuk berbagai device
   - Optimize untuk tiap device
6. User download APK yang sudah dioptimize dari Play Store

## Catatan Penting

⚠️ **File AAB TIDAK bisa diinstall langsung ke device!**
- AAB hanya untuk upload ke Play Store
- Play Store akan generate APK untuk user
- Jika ingin test install langsung, gunakan `flutter build apk` untuk generate APK

## Generate APK untuk Testing

Jika ingin test install langsung (bukan untuk Play Store):

```bash
flutter build apk --release
```

File APK akan ada di: `build/app/outputs/flutter-apk/app-release.apk`

