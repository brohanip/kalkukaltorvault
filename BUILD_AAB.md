# Panduan Build Android App Bundle (AAB) untuk Play Store

## Langkah 1: Generate Keystore

Jika Anda belum memiliki keystore, ikuti langkah berikut:

### Opsi A: Menggunakan Script (Windows)
1. Buka terminal di folder `android`
2. Jalankan: `generate_keystore.bat`
3. Ikuti instruksi yang muncul

### Opsi B: Manual Command
Jalankan perintah berikut di terminal (di folder `android`):

```bash
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 25000 -alias upload
```

**Informasi yang akan diminta:**
- Password untuk keystore (simpan dengan aman!)
- Password untuk key alias (bisa sama dengan keystore password)
- Nama lengkap, organisasi, dll.

**PENTING:** 
- Simpan keystore file dan password dengan aman
- Anda akan membutuhkannya untuk setiap update aplikasi di Play Store
- Jika hilang, Anda tidak bisa update aplikasi yang sudah di-upload

## Langkah 2: Konfigurasi key.properties

1. Buka file `android/key.properties`
2. Isi dengan informasi keystore Anda:

```properties
storePassword=MASUKKAN_PASSWORD_KEYSTORE
keyPassword=MASUKKAN_PASSWORD_KEY
keyAlias=upload
storeFile=../upload-keystore.jks
```

**Catatan:** 
- `storePassword`: Password untuk keystore
- `keyPassword`: Password untuk key alias (biasanya sama dengan storePassword)
- `keyAlias`: Nama alias yang digunakan saat generate keystore (default: upload)
- `storeFile`: Path ke file keystore (relatif dari folder android)

## Langkah 3: Build AAB

Setelah keystore dan key.properties dikonfigurasi, jalankan:

```bash
flutter build appbundle
```

File AAB akan berada di: `build/app/outputs/bundle/release/app-release.aab`

## Langkah 4: Upload ke Play Store

1. Buka [Google Play Console](https://play.google.com/console)
2. Pilih aplikasi Anda (atau buat baru)
3. Masuk ke **Production** → **Create new release**
4. Upload file `app-release.aab`
5. Isi release notes
6. Review dan publish

## Troubleshooting

### Error: "key.properties not found"
- Pastikan file `android/key.properties` sudah dibuat dan diisi dengan benar

### Error: "Keystore file not found"
- Pastikan file keystore berada di folder `android/`
- Periksa path di `key.properties` sudah benar

### Error: "Wrong password"
- Periksa kembali password di `key.properties`
- Pastikan tidak ada spasi di awal/akhir password

### Error: "keyAlias not found"
- Pastikan alias di `key.properties` sama dengan yang digunakan saat generate keystore

## Catatan Keamanan

⚠️ **JANGAN commit file berikut ke Git:**
- `android/key.properties`
- `android/*.jks` atau `android/*.keystore`

Pastikan file-file ini ada di `.gitignore`!

