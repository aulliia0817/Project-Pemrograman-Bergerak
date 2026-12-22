# SplitMate (Flutter)

Aplikasi mobile Flutter berdasarkan desain Figma "SplitMate_Aulia":
Beranda, Riwayat, Split Bill (scan/manual -> teman -> bagi item -> ringkasan -> status bayar),
dan Split Budgeting Perjalanan (kas bersama, kategori, saldo, akhiri perjalanan).

## Menjalankan
1. Pasang Flutter SDK (>= 3.22).
2. Di folder ini, jika folder platform belum ada: `flutter create . --project-name splitmate --org com.splitmate`
   (perintah ini tidak menimpa folder `lib/` dan `pubspec.yaml` Anda; jika pubspec berubah, pastikan `google_fonts` tetap ada).
3. `flutter pub get`
4. `flutter run`

Catatan: font Inter diunduh runtime oleh `google_fonts` (perlu internet; di Android rilis tambahkan permission INTERNET).
Ikon memakai Material Icons sebagai pengganti Lucide; ganti di `lib/theme/app_icons.dart`.

## Scan struk (OCR)
Memakai `image_picker` + `google_mlkit_text_recognition` (OCR di perangkat, offline).
Setelah `flutter create .`, siapkan:
- **iOS** (`ios/Runner/Info.plist`): tambahkan `NSCameraUsageDescription` ("Untuk memotret struk") dan
  `NSPhotoLibraryUsageDescription` ("Untuk memilih foto struk"). Set platform iOS minimal 15.5 di `ios/Podfile`
  (`platform :ios, '15.5'`).
- **Android** (`android/app/build.gradle`): `minSdkVersion 21` atau lebih tinggi.
Hasil OCR bisa salah baca; selalu diperiksa dulu di layar "Periksa item".
Logika parsing ada di `lib/features/split_bill/receipt_parser.dart`.

## Penyimpanan lokal (SQLite)
Memakai `sqflite`. Database `splitmate.db` punya tabel `app_state(key, value)`; data tagihan
(`split_bill`) dan perjalanan (`trips`) disimpan sebagai snapshot JSON setiap ada perubahan (debounce 300 ms)
dan dimuat saat aplikasi dibuka (`lib/data/local_db.dart`). Belum ada data tersimpan = data contoh Figma.
Android/iOS saja (sqflite tidak mendukung web).

### Riwayat
Tagihan otomatis diarsipkan (di tabel yang sama, key `split_bill` -> `history`) begitu sudah punya teman;
perjalanan dibaca dari `trips`. Beranda & tab Riwayat membaca keduanya (`lib/features/home/home_data.dart`),
mengetuk kartu membuka kembali tagihan/perjalanan itu.
