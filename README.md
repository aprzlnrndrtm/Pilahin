# Pilahin

Aplikasi Flutter **Pilahin** untuk mencatat sampah kemasan harian dan
berkonsultasi soal kompos skala kos. Semua jawaban dihasilkan oleh model Gemini
melalui REST `generateContent` dengan paket `http` (tanpa SDK tambahan),
mengikuti pola Modul Praktikum Pemrograman Mobile II.

## Fitur

1. **Cek Sampah** — prompt tunggal (`temperature` 0.4) yang mengubah daftar
   kemasan dan sisa konsumsi menjadi panduan pemilahan, pembersihan, ide
   *upcycle*, dan rekomendasi wadah guna ulang. Hasil otomatis tersimpan ke
   riwayat lokal dan dapat disalin atau dibagikan.
2. **Konsultasi** — percakapan multi-giliran (`temperature` 0.7) untuk kompos
   skala kos. Seluruh riwayat dikirim ulang setiap giliran karena REST bersifat
   *stateless*. Tersedia tombol **Percakapan baru** dan salin jawaban.
3. **Riwayat** — daftar hasil cek sampah yang disimpan dengan
   `shared_preferences`. Dapat dibuka ulang, disalin, dibagikan, atau dihapus.
4. **Peta** — peta lingkungan sekitar (OpenStreetMap) untuk membantu melihat
   lokasi di sekitar area kampus/kos.

## Laporan praktikum

Laporan lengkap (10 bagian, tangkapan layar, potongan kode, dan tabel pengujian)
tersedia di:

- `laporan/laporan_pilahin.md` — sumber Markdown
- `laporan/laporan_pilahin.html` — versi cetak
- `laporan/laporan_pilahin.pdf` — versi PDF siap kumpul

Isi bagian `[Nama Mahasiswa]`, `[NIM]`, `[Kelas]`, dan `[Nama Dosen Pengampu]`
pada sampul sebelum mengumpulkan.

## Struktur berkas

```
lib/
  main.dart                    tema Material 3 hijau + HomePage
  config.dart                  API key, nama model, alamat dasar
  models/
    pesan.dart                 satu giliran percakapan
    riwayat_audit.dart         entitas riwayat hasil cek sampah
  services/
    gemini_service.dart        REST, timeout, retry 429/503, terjemah error
    riwayat_service.dart       penyimpanan lokal + notifikasi perubahan
  pages/
    home_page.dart             IndexedStack + NavigationBar 4 tab
    audit_page.dart            fitur cek sampah (prompt tunggal)
    chat_page.dart             fitur percakapan multi-giliran
    riwayat_page.dart          daftar dan detail riwayat
    peta_page.dart             peta lingkungan (OpenStreetMap)
  widgets/
    markdown_view.dart         gaya Markdown yang seragam
```

## Konfigurasi (wajib sebelum dijalankan)

Buka `lib/config.dart`, lalu isi **dua nilai** berikut langsung di kode —
sama seperti pada modul:

```dart
static const String apiKey = String.fromEnvironment(
  'GEMINI_API_KEY',
  defaultValue: 'GANTI-DENGAN-API-KEY', // ganti dengan key AIza... Anda
);

static const String model = 'GANTI-NAMA-MODEL'; // ganti dengan nama model
```

Setelah itu cukup jalankan `flutter run` (tanpa argumen tambahan).

> Nama model bisa dilihat di halaman Models pada dokumentasi Gemini API.
> Pilih model Flash yang stabil dan tersedia pada free tier.

### Alternatif: key lewat `--dart-define` (opsional)

Jika tidak ingin menulis key di kode, biarkan `defaultValue` tetap
`GANTI-DENGAN-API-KEY`, lalu jalankan:

```
flutter run --dart-define=GEMINI_API_KEY=KEY-ANDA
```

Nama model tetap diatur di `lib/config.dart`. Jangan membagikan atau
meng-commit key asli.

> Aplikasi akan menampilkan pesan yang jelas bila API key atau nama model masih
> berupa nilai pengganti `GANTI-...`.

Contoh menjalankan di Chrome:

```
flutter run -d chrome --dart-define=GEMINI_API_KEY=KEY-ANDA
```

## Menjalankan

Setelah `lib/config.dart` diisi:

```
flutter pub get
flutter run
```

Bila memakai cara `--dart-define`:

```
flutter run --dart-define=GEMINI_API_KEY=KEY-ANDA
```

Untuk APK rilis:

```
flutter build apk
```

atau, bila key diberikan saat build:

```
flutter build apk --dart-define=GEMINI_API_KEY=KEY-ANDA
```

Izin `android.permission.INTERNET` sudah ditambahkan pada
`android/app/src/main/AndroidManifest.xml`.

## Keamanan API key

- Key dikirim melalui header `x-goog-api-key`, bukan parameter URL.
- Jangan menuliskan key asli di kode sumber atau mengunggahnya ke repositori.
- Gunakan free tier tanpa mengaktifkan billing selama praktikum.
- Bila key bocor, hapus lalu buat key baru di Google AI Studio.
- Untuk aplikasi produksi, panggil Gemini lewat server perantara agar key tidak
  berada di aplikasi mobile.

## Pengujian error

- **API key salah** → pesan `API key tidak valid atau belum diisi (kode 400)`.
- **Nama model salah** → pesan `Model tidak ditemukan (404)`.
- **Tanpa internet** → pesan `Tidak dapat terhubung ke server`.
- **429 / 503** → dicoba ulang otomatis 3 kali (jeda 2, 4, 8 detik).

## Perintah bantu

```
flutter analyze
flutter test
flutter run -d chrome
```
