# Setup Premium Feature - Kalkulator Vault

Panduan lengkap untuk setup fitur premium dengan in-app purchase.

## 📋 Overview

Fitur premium memungkinkan user untuk:
- ✅ Menghapus semua iklan (No Ads)
- ✅ Pengalaman aplikasi yang lebih lancar
- ✅ Dukungan prioritas

## 🔧 Setup Google Play Console (Android)

### 1. Buat In-App Product

1. Buka [Google Play Console](https://play.google.com/console)
2. Pilih aplikasi **Kalkulator Vault**
3. Masuk ke **Monetize** > **Products** > **In-app products**
4. Klik **Create product**
5. Isi informasi:
   - **Product ID**: `premium_remove_ads` (harus sama dengan di `premium_service.dart`)
   - **Name**: Premium - Remove Ads
   - **Description**: Remove all ads and enjoy premium experience
   - **Price**: Set harga sesuai keinginan (contoh: Rp 25.000)
   - **Status**: Active

### 2. Konfigurasi Product

Setelah product dibuat, pastikan:
- Status: **Active**
- Product type: **Managed product** (pembelian sekali, tidak perlu subscription)

### 3. License Testing (Untuk Testing)

Untuk testing sebelum release:

1. Masuk ke **Settings** > **License testing**
2. Tambahkan email Gmail yang akan digunakan untuk testing
3. Email tersebut bisa melakukan purchase tanpa benar-benar membayar

## 📱 Setup App Store Connect (iOS)

### 1. Buat In-App Purchase Product

1. Buka [App Store Connect](https://appstoreconnect.apple.com)
2. Pilih aplikasi
3. Masuk ke **Features** > **In-App Purchases**
4. Klik **+** untuk create product
5. Pilih **Non-Consumable** (pembelian sekali)
6. Isi informasi:
   - **Product ID**: `premium_remove_ads_ios`
   - **Reference Name**: Premium Remove Ads
   - **Price**: Set harga

## 💻 Setup di Code

### 1. Update Product ID (Jika Perlu)

File: `lib/services/premium_service.dart`

```dart
static const String premiumProductId = 'premium_remove_ads'; // Android
static const String premiumProductIdIOS = 'premium_remove_ads_ios'; // iOS
```

**PENTING**: Product ID harus sama persis dengan yang dibuat di Google Play Console / App Store Connect!

### 2. Testing

Untuk testing di Android:

1. Build aplikasi dalam mode **release** atau **debug** dengan signature yang sama
2. Install di device yang login dengan akun Gmail yang ada di License Testing
3. Coba purchase, akan muncul pesan "This is a test purchase"

### 3. Test Product IDs

Google Play menyediakan test product IDs:
- `android.test.purchased` - Simulasi purchase berhasil
- `android.test.canceled` - Simulasi purchase dibatalkan
- `android.test.refunded` - Simulasi refund

## 🔐 Security & Verification

### Verifikasi Purchase (Recommended untuk Production)

Untuk production, sebaiknya verify purchase di server Anda sendiri:

1. Buat backend API untuk verify purchase token
2. Kirim purchase token dari app ke server
3. Server verify ke Google Play API / App Store API
4. Server return status verified
5. App activate premium berdasarkan response server

Contoh flow:
```
App → Purchase → Get Token → Send to Server
Server → Verify with Google/Apple → Return Status
App → Activate Premium (if verified)
```

## 📊 Monitoring & Analytics

### Track Premium Purchases

Anda bisa track:
- Jumlah user premium
- Revenue dari premium
- Conversion rate (free → premium)

Di Google Play Console:
- **Monetize** > **Revenue** > **In-app products**

## 🚀 Deployment Checklist

Sebelum release ke production:

- [ ] Product ID sudah dibuat di Google Play Console / App Store
- [ ] Product status: **Active**
- [ ] Harga sudah diset dengan benar
- [ ] Test purchase berhasil di test account
- [ ] UI premium screen sudah sesuai
- [ ] Premium status persist setelah restart app
- [ ] Restore purchase berfungsi
- [ ] Ads tidak muncul untuk user premium

## 🐛 Troubleshooting

### Purchase tidak muncul

1. Pastikan Product ID sama persis dengan di Console
2. Pastikan product status **Active**
3. Pastikan app sudah di-sign dengan keystore yang benar
4. Untuk testing, pastikan email ada di License Testing

### "Product tidak ditemukan"

1. Tunggu beberapa menit setelah create product (butuh waktu sync)
2. Pastikan app sudah di-build dengan product ID yang benar
3. Check console log untuk error detail

### Premium tidak persist

1. Check SharedPreferences permission
2. Check apakah `_setPremiumStatus` dipanggil setelah purchase
3. Check log untuk error saat save premium status

## 📝 Notes

- Premium status disimpan di SharedPreferences (local)
- Untuk security lebih baik, implement server-side verification
- Product ID case-sensitive, pastikan sama persis
- Test dengan test account sebelum release production

## 🔗 Resources

- [Google Play Billing Documentation](https://developer.android.com/google/play/billing)
- [In-App Purchase Flutter Package](https://pub.dev/packages/in_app_purchase)
- [App Store In-App Purchase Guide](https://developer.apple.com/in-app-purchase/)

