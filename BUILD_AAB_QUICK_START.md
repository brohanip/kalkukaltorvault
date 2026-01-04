# Quick Start: Build AAB untuk Play Store

## ⚠️ ERROR: Keystore belum dibuat!

Error yang muncul:
```
Keystore file 'C:\tes flutter\kalkulatorvault\android\upload-keystore.jks' not found
```

## Solusi: Buat Keystore Dulu

### Langkah 1: Generate Keystore

Buka terminal/PowerShell di folder `android` dan jalankan:

```powershell
cd android
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 25000 -alias upload
```

**Informasi yang akan diminta:**
1. **Password untuk keystore** (simpan dengan aman!)
2. **Konfirmasi password**
3. **Nama lengkap Anda**
4. **Nama unit organisasi**
5. **Nama organisasi**
6. **Nama kota**
7. **Nama provinsi/state**
8. **Kode negara (2 huruf, contoh: ID untuk Indonesia)**
9. **Konfirmasi informasi**

**PENTING:** 
- Simpan password keystore dengan aman!
- Anda akan membutuhkannya untuk setiap update aplikasi
- Jika hilang, tidak bisa update aplikasi yang sudah di-upload

### Langkah 2: Update key.properties

Setelah keystore dibuat, edit file `android/key.properties`:

```properties
storePassword=MASUKKAN_PASSWORD_KEYSTORE_DISINI
keyPassword=MASUKKAN_PASSWORD_KEY_DISINI
keyAlias=upload
storeFile=../upload-keystore.jks
```

**Catatan:** 
- `storePassword` dan `keyPassword` biasanya sama (password yang Anda masukkan saat generate keystore)
- `keyAlias` harus sama dengan yang digunakan saat generate (default: `upload`)

### Langkah 3: Build AAB

Setelah keystore dan key.properties dikonfigurasi:

```powershell
cd "C:\tes flutter\kalkulatorvault"
flutter build appbundle
```

File AAB akan ada di: `build/app/outputs/bundle/release/app-release.aab`

---

## Alternatif: Build tanpa keystore (untuk testing)

Jika hanya ingin test build tanpa keystore, kita bisa modifikasi build.gradle.kts untuk skip signing. Tapi **TIDAK DISARANKAN** untuk production/Play Store.

