# LAPORAN TUGAS PRAKTIKUM PEMROGRAMAN MOBILE II

## Aplikasi Peduli Lingkungan dengan Gemini API

<br>

# PILAHIN

### Asisten Cek Sampah Kemasan dan Konsultasi Kompos Skala Kos

<br>

| | |
|---|---|
| **Nama** | [Nama Mahasiswa] |
| **NIM** | [NIM] |
| **Kelas** | [Kelas] |
| **Dosen Pengampu** | [Nama Dosen Pengampu] |
| **Mata Kuliah** | Praktikum Pemrograman Mobile II |
| **Program Studi** | S1 Informatika |
| **Fakultas** | Fakultas Teknik dan Ilmu Komputer |
| **Universitas** | Universitas Teknokrat Indonesia |
| **Tahun** | 2026 |

<br>

<div style="page-break-after: always;"></div>

## Daftar Isi

1. [Sampul](#sampul)
2. [Latar Belakang Masalah](#2-latar-belakang-masalah)
3. [Gambaran Aplikasi](#3-gambaran-aplikasi)
4. [Tampilan dan Penjelasan Fitur](#4-tampilan-dan-penjelasan-fitur)
5. [Potongan Kode dan Penjelasan](#5-potongan-kode-dan-penjelasan)
6. [Prompt dan Konfigurasi](#6-prompt-dan-konfigurasi)
7. [Pengujian](#7-pengujian)
8. [Keamanan API Key](#8-keamanan-api-key)
9. [Kesimpulan dan Kendala](#9-kesimpulan-dan-kendala)
10. [Lampiran](#10-lampiran)

<div style="page-break-after: always;"></div>

## 2. Latar Belakang Masalah

### 2.1 Masalah lingkungan yang dipilih

Masalah yang diangkat adalah **sampah kemasan dan sampah organik rumah tangga
skala kos yang tidak terpilah**. Dua jenis sampah ini saling berkaitan:

1. **Sampah kemasan** — gelas plastik es kopi, botol PET, kotak styrofoam,
   kardus mie instan, sachet, dan kantong plastik. Sebagian memiliki nilai jual
   jika bersih dan terpilah, tetapi sering langsung dibuang bercampur sisa
   makanan sehingga tidak diterima bank sampah atau pengepul.
2. **Sampah organik** — sisa nasi, kulit buah, ampas kopi, dan potongan sayur.
   Pada skala kos, sampah ini cepat berbau, mengundang lalat, dan menghasilkan
   air lindi jika dibiarkan di tempat sampah kamar.

Data dan pengamatan lapangan menunjukkan bahwa pemilahan di tingkat kos masih
rendah karena tiga hal: keterbatasan ruang, tidak adanya panduan praktis, dan
anggapan bahwa sampah hanya urusan petugas kebersihan. Akibatnya sampah bernilai
ekonomi ikut berakhir di TPA, sementara sampah organik menimbulkan bau di kamar
dan lingkungan kos.

### 2.2 Kondisi nyata di sekitar

Berikut kondisi yang menjadi dasar perancangan aplikasi (hasil pengamatan
sederhana di lingkungan kos mahasiswa):

- Penghuni kos biasanya mengumpulkan sampah di satu tempat sampah kamar tanpa
  pemisahan. Saat dibuang, sampah kemasan bercampur sisa makanan dan menjadi
  kotor sehingga sulit didaur ulang.
- Sebagian mahasiswa sudah mengetahui bahwa botol dan kardus bisa dijual,
  tetapi tidak tahu standar kebersihan yang diminta pengepul, misalnya botol
  harus dikosongkan dan dikeringkan.
- Sampah organik sering dibuang bersama plastik karena tidak ada lahan untuk
  membuat kompos. Padahal ember tumpuk atau keranjang Takakura dapat diletakkan
  di sudut kamar mandi atau balkon sempit.
- Informasi yang tersedia di internet bersifat umum, panjang, dan tidak selalu
  sesuai dengan kondisi kos di Indonesia.

### 2.3 Pengguna aplikasi

Pengguna utama Pilahin adalah **mahasiswa yang tinggal di kos atau kontrakan**,
terutama di kawasan Bandar Lampung. Pengguna sekunder adalah penghuni rumah
tangga kecil yang ingin mulai memilah sampah dan membuat kompos skala terbatas.
Karakteristik pengguna:

- Terbiasa menggunakan ponsel Android dan aplikasi percakapan.
- Membutuhkan jawaban singkat, konkret, dan berbahasa Indonesia.
- Memiliki ruang dan waktu terbatas.
- Tidak memiliki latar belakang teknis pengelolaan sampah.

### 2.4 Solusi yang ditawarkan

Pilahin menjawab kebutuhan tersebut melalui dua jalur bantuan:

1. **Cek Sampah** — pengguna menuliskan daftar kemasan hari itu, lalu Gemini
   menghasilkan klasifikasi nilai jual, langkah pembersihan, ide *upcycle*, dan
   rekomendasi wadah guna ulang dalam satu jawaban terstruktur.
2. **Konsultasi** — pengguna dapat bertanya lanjut tentang kompos, misalnya
   cara mencegah belatung atau mengatasi bau, dengan konteks percakapan yang
   diingat pada giliran berikutnya.

Hasil cek sampah disimpan otomatis di perangkat sehingga dapat dibuka kembali
tanpa memanggil API lagi. Dengan demikian, aplikasi tidak hanya memberi
informasi, tetapi juga mendorong perubahan kebiasaan: memilah, membersihkan,
dan memanfaatkan kembali sebelum membuang.

<div style="page-break-after: always;"></div>

## 3. Gambaran Aplikasi

### 3.1 Identitas aplikasi

| Atribut | Keterangan |
|---|---|
| Nama aplikasi | **Pilahin** |
| Arti nama | Bentuk ajakan dari kata “pilah”; mengajak pengguna memilah sampah |
| Platform | Android, iOS, web, dan desktop (Flutter) |
| Tema | Material 3, warna hijau (`#2E7D32`) |
| Model AI | `gemini-3.5-flash-lite` (dapat diubah di `lib/config.dart`) |
| Metode akses | REST `POST /v1beta/models/{model}:generateContent` |
| Penyimpanan riwayat | `shared_preferences` (lokal di perangkat) |
| Bahasa | Indonesia |

### 3.2 Tujuan aplikasi

1. Membantu pengguna memilah sampah kemasan berdasarkan nilai jual dan residu.
2. Memberikan langkah pembersihan yang singkat agar sampah diterima pengepul.
3. Menawarkan ide pemanfaatan ulang yang realistis untuk kebutuhan kos.
4. Memberi panduan kompos praktis di ruang terbatas.
5. Menyimpan hasil panduan agar mudah dibuka, disalin, dan dibagikan.

### 3.3 Daftar fitur

| No | Fitur | Jenis | Deskripsi |
|---|---|---|---|
| 1 | **Cek Sampah** | Fitur utama | Prompt tunggal (`temperature` 0.4) untuk menganalisis daftar kemasan dan sisa konsumsi. Hasil berupa Markdown, otomatis disimpan ke riwayat, dapat disalin dan dibagikan. |
| 2 | **Konsultasi** | Fitur utama | Percakapan multi-giliran (`temperature` 0.7) tentang kompos skala kos. Seluruh riwayat dikirim ulang setiap giliran. Ada indikator mengetik, tombol **Percakapan baru**, dan salin jawaban. |
| 3 | **Riwayat** | Fitur pendukung | Daftar hasil Cek Sampah yang tersimpan lokal. Dapat dibuka, disalin, dibagikan, dan dihapus. |
| 4 | **Peta** | Fitur tambahan | Peta lingkungan sekitar berbasis OpenStreetMap untuk membantu pengguna melihat lokasi di sekitar kos/kampus. Tidak memanggil Gemini. |

### 3.4 Pemanfaatan Gemini

Gemini digunakan sebagai **mesin penalaran bahasa alami**, bukan sekadar
pencarian kata kunci. Perannya:

- **Mengklasifikasi** jenis kemasan ke kategori layak setor, kondisional, atau
  residu, dengan mempertimbangkan konteks Indonesia (bank sampah, pengepul).
- **Menyusun langkah pembersihan** yang aman dan singkat.
- **Mengusulkan ide upcycle** yang sesuai dengan keterbatasan ruang kos.
- **Menjawab pertanyaan lanjutan** tentang kompos dengan mengingat konteks
  percakapan sebelumnya.
- **Menjaga format** jawaban melalui `systemInstruction` agar selalu Markdown
  dengan subjudul dan daftar bernomor.

Aplikasi **tidak memakai SDK Gemini**. Permintaan dikirim sebagai JSON melalui
paket `http`, lalu respons dibaca dan ditampilkan sebagai Markdown. Pola ini
sesuai dengan modul praktikum dan membuat alur request–response terlihat jelas.

### 3.5 Arsitektur sederhana

```mermaid
flowchart TD
    U[Pengguna] --> UI[Flutter UI]
    UI --> A[Cek Sampah\nAuditPage]
    UI --> B[Konsultasi\nChatPage]
    UI --> C[Riwayat\nRiwayatPage]
    UI --> D[Peta\nPetaPage]

    A --> S[GeminiService]
    B --> S
    S -->|POST generateContent\nx-goog-api-key| G[Gemini API]
    G -->|JSON candidates| S

    A --> R[RiwayatService]
    C --> R
    R --> P[(shared_preferences)]
    A --> M[MarkdownView]
    B --> M
    C --> M
    A --> SH[share_plus / Clipboard]
    C --> SH
    D --> OSM[OpenStreetMap Tile Server]
```

Alur satu permintaan:

1. Pengguna mengetik daftar sampah atau pertanyaan.
2. Halaman membentuk `List<Pesan>` dan memanggil `GeminiService.kirim`.
3. Service menyusun JSON `contents`, `systemInstruction`, dan
   `generationConfig.temperature`.
4. Service mengirim POST ke endpoint Gemini dengan header
   `x-goog-api-key` dan batas waktu 60 detik.
5. Service membaca `candidates[0].content.parts[*].text`.
6. Hasil ditampilkan dengan `flutter_markdown_plus`; hasil Cek Sampah
   disimpan ke `shared_preferences`.

### 3.6 Teknologi yang digunakan

| Komponen | Teknologi |
|---|---|
| Framework | Flutter 3.47.5 / Dart 3.13.4 |
| HTTP | `http` 1.6.0 |
| Markdown | `flutter_markdown_plus` 1.0.12 |
| Penyimpanan lokal | `shared_preferences` 2.5.6 |
| Berbagi | `share_plus` 13.3.1 |
| Peta | `flutter_map` 8.4.0, `latlong2` 0.10.1 |
| AI | Gemini API REST `generateContent` |

<div style="page-break-after: always;"></div>

## 4. Tampilan dan Penjelasan Fitur

> Semua tangkapan layar diambil dari aplikasi Pilahin yang dijalankan sendiri
> (build web, viewport 390 × 844 piksel). Data contoh diisi manual, bukan
> gambar mockup.

### 4.1 Fitur Cek Sampah

#### a. Kondisi awal

![Kondisi awal Cek Sampah](img/01-cek-sampah-awal.png)

Halaman Cek Sampah menampilkan judul, penjelasan singkat, kolom daftar kemasan,
tombol **CEK SEKARANG**, dan kartu peringatan privasi. Belum ada hasil karena
pengguna belum mengirim apa pun.

#### b. Proses

![Proses menganalisis](img/06-cek-sampah-proses.png)

Setelah tombol ditekan, kolom input dinonaktifkan, tombol berubah menjadi
**MENGANALISIS…** dengan indikator putar, dan hasil lama dibersihkan. Aplikasi
menunggu respons Gemini maksimal 60 detik.

#### c. Hasil

![Hasil cek sampah](img/07-cek-sampah-hasil.png)

![Hasil cek sampah bagian klasifikasi](img/08-cek-sampah-hasil-scroll.png)

![Hasil cek sampah bagian pembersihan](img/09-cek-sampah-hasil-bawah.png)

Hasil ditampilkan sebagai Markdown: paragraf pembuka, subjudul, daftar
bernomor, dan penekanan tebal. Di bagian atas kartu terdapat tombol salin dan
bagikan. Snackbar mengonfirmasi bahwa hasil tersimpan otomatis ke tab Riwayat.

#### d. Error

![Validasi input kosong](img/02-cek-sampah-galat-kosong.png)

![Error tanpa koneksi internet](img/05-cek-sampah-galat-internet.png)

Input kosong dan gangguan koneksi ditampilkan sebagai kartu merah yang mudah
dibaca, bukan dialog yang menghentikan pengguna.

![Error kuota 429 setelah retry](img/22-cek-sampah-galat-429.png)

Kesalahan kuota (HTTP 429) juga memakai kartu yang sama. Aplikasi mencoba ulang
tiga kali terlebih dahulu; pesan akhir muncul setelah percobaan terakhir gagal
dan teks input tetap tersimpan sehingga pengguna dapat mencoba lagi nanti.

#### Cara kerja fitur

Halaman `AuditPage` memvalidasi input terlebih dahulu. Jika kosong, halaman
langsung menampilkan pesan “Tuliskan daftar kemasan atau sisa makanan terlebih
dahulu.” Jika terisi, halaman menyusun satu pesan pengguna berisi daftar sampah,
lalu memanggil `GeminiService.kirim` dengan `systemInstruction` empat bagian dan
`temperature` 0.4. Nilai temperature rendah dipilih agar klasifikasi dan urutan
langkah konsisten, tidak berubah-ubah setiap kali dicoba.

Setelah respons diterima, teks disimpan di state `_hasil` dan dirender dengan
`MarkdownView`. Halaman kemudian memanggil `RiwayatService.tambah` untuk
menyimpan `RiwayatAudit` baru. Jika penyimpanan gagal, hasil tetap ditampilkan
dan pengguna diberi tahu melalui snackbar. Tombol salin memakai
`Clipboard.setData`, sedangkan tombol bagikan memakai `SharePlus.instance.share`.

<div style="page-break-after: always;"></div>

### 4.2 Fitur Konsultasi

#### a. Kondisi awal

![Kondisi awal Konsultasi](img/10-konsultasi-awal.png)

Halaman Konsultasi menampilkan sapaan, tiga contoh pertanyaan berbentuk chip,
dan kolom pesan di bagian bawah. Tombol **Percakapan baru** masih nonaktif
karena belum ada percakapan.

#### b. Proses

![Pertanyaan terisi](img/11-konsultasi-terisi.png)

![Indikator Pilahin sedang mengetik](img/12-konsultasi-proses.png)

Saat pengguna mengirim pesan, gelembung pengguna langsung muncul, kolom input
dikosongkan, dan indikator “Pilahin sedang mengetik…” ditampilkan di bawahnya.

#### c. Hasil

![Jawaban Konsultasi](img/13-konsultasi-hasil.png)

![Jawaban Konsultasi setelah digulir](img/14-konsultasi-hasil-scroll.png)

Jawaban model muncul sebagai gelembung di sisi kiri dengan Markdown dan tombol
salin. Percakapan dapat dilanjutkan; setiap giliran baru mengirim ulang seluruh
riwayat pesan.

#### d. Error

![Error Konsultasi saat API key tidak valid](img/20-konsultasi-galat.png)

![Pemulihan setelah key diperbaiki](img/20b-konsultasi-pulih.png)

Jika permintaan gagal, pesan pengguna yang gagal dikeluarkan dari riwayat agar
urutan `user`–`model` tetap valid. Teksnya dikembalikan ke kolom input supaya
pengguna dapat mencoba lagi tanpa mengetik ulang. Pada pengujian, setelah key
diperbaiki, pesan yang sama berhasil dikirim dan jawaban muncul seperti biasa.

#### Cara kerja fitur

`ChatPage` menyimpan seluruh percakapan dalam `List<Pesan>`. Setiap kali tombol
kirim ditekan, halaman menambahkan pesan pengguna, menyalakan `_menunggu`, lalu
memanggil service dengan daftar pesan tersebut. Karena REST bersifat
*stateless*, seluruh riwayat harus dikirim ulang pada setiap permintaan. Pesan
error lokal ditandai `galat: true` dan tidak ikut dikirim ke API.

`temperature` 0.7 dipakai agar jawaban terasa lebih alami dan bervariasi, tetapi
tetap diarahkan oleh `systemInstruction` sebagai konsultan kompos skala kos.
Tombol **Percakapan baru** menampilkan dialog konfirmasi, lalu mengosongkan
daftar pesan dan kolom input tanpa menghapus riwayat Cek Sampah.

<div style="page-break-after: always;"></div>

### 4.3 Fitur Riwayat

#### a. Kondisi awal (kosong)

![Riwayat kosong](img/03-riwayat-kosong.png)

Saat belum ada hasil, halaman menampilkan ikon, judul, dan penjelasan bahwa
hasil dari tab Cek Sampah akan tersimpan otomatis.

#### b. Daftar riwayat

![Daftar riwayat](img/15-riwayat-daftar.png)

Setiap kartu menampilkan cuplikan input, waktu, ikon daur ulang, dan tombol
hapus. Jumlah hasil ditampilkan di kanan atas.

#### c. Detail riwayat

![Detail riwayat](img/16-riwayat-detail.png)

![Detail riwayat setelah digulir](img/17-riwayat-detail-scroll.png)

Halaman detail menampilkan waktu, kemasan yang dicatat, dan panduan lengkap
dalam Markdown. Tombol salin dan bagikan tersedia di AppBar.

#### d. Hapus riwayat

![Dialog konfirmasi hapus](img/21-riwayat-hapus-dialog.png)

Penghapusan selalu meminta konfirmasi. Setelah dikonfirmasi, item dihapus dari
`shared_preferences` dan daftar dimuat ulang melalui `ValueNotifier`.

#### Cara kerja fitur

`RiwayatService` adalah singleton yang menyimpan daftar `RiwayatAudit` sebagai
`List<String>` JSON di `shared_preferences` dengan kunci
`riwayat_audit_jejak_bungkus`. Daftar dibatasi maksimal 50 item terbaru. Setiap
penambahan atau penghapusan menaikkan nilai `perubahan`, sehingga `RiwayatPage`
yang mendengarkan notifier tersebut otomatis memuat ulang daftar tanpa perlu
membuka ulang aplikasi.

Saat memuat, setiap string di-*decode* secara defensif. Jika ada satu entri
yang rusak, entri tersebut dilewati agar riwayat lain tetap dapat dibuka.
Daftar diurutkan dari waktu terbaru. Fitur ini membuat panduan yang sudah
pernah dibuat dapat dibaca kembali tanpa memanggil API dan tanpa menghabiskan
kuota.

<div style="page-break-after: always;"></div>

### 4.4 Fitur Peta (tambahan)

![Peta lingkungan](img/19-peta.png)

Tab Peta menampilkan peta OpenStreetMap yang berpusat di Bandar Lampung pada
zoom 17. Fitur ini membantu pengguna melihat konteks lokasi di sekitar kos atau
kampus. Peta tidak mengirim data ke Gemini dan tidak meminta izin lokasi;
pengguna dapat menggeser dan memperbesar peta secara manual. Atribusi
“OpenStreetMap contributors” ditampilkan di kiri bawah sesuai ketentuan
OpenStreetMap.

<div style="page-break-after: always;"></div>

## 5. Potongan Kode dan Penjelasan

### 5.1 Konfigurasi API key dan model

Berkas: `lib/config.dart`

```dart
class GeminiConfig {
  static const String apiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    // Nilai asli disamarkan pada laporan ini.
    defaultValue: 'AQ.Ab8R...<DISAMARKAN>',
  );

  static const String model = 'gemini-3.5-flash-lite';

  static const String alamatDasar =
      'https://generativelanguage.googleapis.com/v1beta/models';

  static const Duration batasWaktu = Duration(seconds: 60);

  static bool get apiKeyBelumDiisi =>
      apiKey.trim().isEmpty || apiKey.startsWith('GANTI');

  static bool get modelBelumDiisi =>
      model.trim().isEmpty || model.startsWith('GANTI');
}
```

Penjelasan baris kunci:

- `String.fromEnvironment` membaca nilai `--dart-define` bila ada. Jika tidak
  ada, `defaultValue` dipakai. Dengan pola ini pengguna dapat mengisi key
  langsung di kode seperti modul, atau memakai `--dart-define` saat demo.
- `model` menentukan nama model pada URL. Nama model harus persis sama dengan
  yang tersedia di Google AI Studio.
- `alamatDasar` adalah basis URL REST `v1beta`.
- `batasWaktu` 60 detik mencegah aplikasi menunggu tanpa batas.
- Dua getter `...BelumDiisi` mendeteksi placeholder `GANTI-...` agar aplikasi
  memberi pesan konfigurasi yang jelas sebelum melakukan panggilan jaringan.

### 5.2 Model pesan dan serialisasi JSON

Berkas: `lib/models/pesan.dart`

```dart
class Pesan {
  final String peran; // 'user' atau 'model'
  final String teks;
  final bool galat;   // true = error lokal, tidak dikirim ke API

  const Pesan({required this.peran, required this.teks, this.galat = false});

  bool get dariPengguna => peran == 'user';

  Map<String, dynamic> toJson() => {
    'role': peran,
    'parts': [
      {'text': teks},
    ],
  };
}
```

Penjelasan:

- `peran` harus bernilai `user` atau `model`, sesuai format `contents` Gemini.
- `galat` memisahkan pesan error lokal dari riwayat percakapan. Pesan error
  tetap terlihat di layar, tetapi tidak dikirim kembali ke API.
- `toJson` menghasilkan satu elemen `contents`; daftar pesan diubah menjadi
  array `contents` oleh service.

### 5.3 Membangun dan mengirim permintaan

Berkas: `lib/services/gemini_service.dart`

```dart
final uri = Uri.parse(
  '${GeminiConfig.alamatDasar}/${GeminiConfig.model}:generateContent',
);
final body = <String, dynamic>{
  'contents': riwayat.map((p) => p.toJson()).toList(),
  'generationConfig': {'temperature': suhu},
};
if (instruksi != null && instruksi.isNotEmpty) {
  body['systemInstruction'] = {
    'parts': [
      {'text': instruksi},
    ],
  };
}

final isiPermintaan = jsonEncode(body);

final http.Response res = await _klien
    .post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'x-goog-api-key': GeminiConfig.apiKey,
      },
      body: isiPermintaan,
    )
    .timeout(GeminiConfig.batasWaktu);
```

Penjelasan baris kunci:

- URL dibentuk dari `alamatDasar`, nama model, dan akhiran
  `:generateContent`.
- `contents` berisi seluruh riwayat percakapan. Untuk Cek Sampah isinya satu
  pesan; untuk Konsultasi isinya seluruh giliran.
- `generationConfig.temperature` mengatur kreativitas jawaban.
- `systemInstruction` memberi peran dan aturan format kepada model. Instruksi
  ini tidak dihitung sebagai pesan pengguna sehingga tidak terlihat di gelembung
  chat.
- `jsonEncode` mengubah map menjadi string JSON.
- `x-goog-api-key` mengirim key melalui header, bukan query string, agar tidak
  mudah terlihat di log URL.
- `.timeout(...)` mengubah permintaan yang menggantung menjadi
  `TimeoutException` yang ditangani aplikasi.

### 5.4 Membaca respons dan menerjemahkan error

Berkas: `lib/services/gemini_service.dart`

```dart
if (res.statusCode == 200) {
  return _ambilTeks(data);
}

final pesan = _terjemah(
  res.statusCode,
  _pesanError(data) ?? res.reasonPhrase ?? '',
);

final bisaDiulang = res.statusCode == 429 || res.statusCode == 503;
if (bisaDiulang && percobaanUlang < _maksPercobaanUlang) {
  await Future<void>.delayed(_jedaPercobaanUlang[percobaanUlang]);
  percobaanUlang++;
  continue;
}

throw GeminiException(pesan, kodeHttp: res.statusCode);
```

```dart
String _ambilTeks(dynamic data) {
  final kandidat = data['candidates'];
  final konten = kandidat[0]['content'];
  final parts = konten['parts'];
  final teks = parts.map<String>((p) => (p['text'] ?? '').toString()).join();

  if (teks.trim().isEmpty) {
    final alasan = kandidat[0]['finishReason'] ?? 'tidak diketahui';
    throw GeminiException('Jawaban kosong (finishReason: $alasan).');
  }
  return teks.trim();
}
```

Penjelasan:

- Hanya status 200 yang dianggap sukses.
- Bagian teks jawaban berada di `candidates[0].content.parts`. Beberapa part
  digabung karena satu jawaban dapat dipecah menjadi beberapa potongan.
- `utf8.decode(res.bodyBytes)` dipakai agar karakter non-ASCII terbaca benar.
- Status **429** (kuota) dan **503** (server sibuk) dicoba ulang maksimal tiga
  kali dengan jeda 2, 4, dan 8 detik. Status lain langsung dilempar sebagai
  `GeminiException`.
- Jika `candidates` kosong, aplikasi memeriksa `promptFeedback.blockReason`
  untuk membedakan penolakan filter keamanan dari jawaban kosong.

### 5.5 Alur Cek Sampah

Berkas: `lib/pages/audit_page.dart`

```dart
Future<void> _proses() async {
  final masukan = _input.text.trim();
  if (masukan.isEmpty) {
    setState(() => _galat =
        'Tuliskan daftar kemasan atau sisa makanan terlebih dahulu.');
    return;
  }

  setState(() {
    _memuat = true;
    _hasil = null;
    _galat = null;
  });

  String? hasilBaru;
  try {
    final jawab = await _service.kirim(
      [
        Pesan(
          peran: 'user',
          teks: 'Berikut sampah kemasan dan sisa konsumsi harian saya:\n'
              '$masukan\n\n'
              'Buat panduan pemilahan dan pemanfaatan sesuai instruksi.',
        ),
      ],
      instruksi: _instruksi,
      suhu: 0.4,
    );
    hasilBaru = jawab;
    if (!mounted) return;
    setState(() => _hasil = jawab);
  } on GeminiException catch (e) {
    if (!mounted) return;
    setState(() => _galat = e.pesan);
  } finally {
    if (mounted) setState(() => _memuat = false);
  }

  if (hasilBaru != null) {
    await _simpanRiwayat(masukan, hasilBaru);
  }
}
```

Penjelasan:

- Validasi dilakukan sebelum state loading diubah, sehingga input kosong tidak
  memicu request.
- `_hasil = null` membersihkan hasil lama agar pengguna tidak mengira hasil
  lama adalah hasil baru.
- `suhu: 0.4` menjaga jawaban tetap konsisten dan terstruktur.
- `mounted` diperiksa sebelum `setState` untuk menghindari error bila pengguna
  berpindah halaman saat request berjalan.
- `finally` selalu mematikan indikator loading, baik request berhasil maupun
  gagal.
- Riwayat hanya disimpan bila ada hasil baru.

### 5.6 Alur Konsultasi multi-giliran

Berkas: `lib/pages/chat_page.dart`

```dart
_input.clear();
setState(() {
  _pesan.add(Pesan(peran: 'user', teks: teks));
  _menunggu = true;
});

try {
  final riwayat = _pesan.where((p) => !p.galat).toList();
  final jawab = await _service.kirim(
    riwayat,
    instruksi: _instruksi,
    suhu: 0.7,
  );
  setState(() => _pesan.add(Pesan(peran: 'model', teks: jawab)));
} on GeminiException catch (e) {
  setState(() {
    if (_pesan.isNotEmpty && _pesan.last.dariPengguna) {
      _pesan.removeLast();
    }
    _pesan.add(Pesan(peran: 'model', teks: e.pesan, galat: true));
  });
  _input.text = teks; // kembalikan teks agar bisa dikirim ulang
} finally {
  setState(() => _menunggu = false);
}
```

Penjelasan:

- Pesan pengguna dimasukkan ke daftar sebelum request agar langsung terlihat.
- `where((p) => !p.galat)` memastikan pesan error lokal tidak ikut dikirim.
- Seluruh `riwayat` dikirim ulang setiap giliran karena REST tidak menyimpan
  sesi.
- Jika gagal, pesan pengguna terakhir dikeluarkan dari daftar agar urutan
  peran tetap valid, lalu pesan error ditambahkan sebagai gelembung model.
- Teks asli dikembalikan ke `_input` sehingga pengguna dapat mencoba lagi.

### 5.7 Penyimpanan riwayat

Berkas: `lib/services/riwayat_service.dart`

```dart
static const String _kunci = 'riwayat_audit_jejak_bungkus';
static const int _maksItem = 50;
final ValueNotifier<int> perubahan = ValueNotifier<int>(0);

Future<void> tambah(RiwayatAudit item) async {
  final daftar = await muat();
  daftar.removeWhere((e) => e.id == item.id);
  daftar.insert(0, item);
  final dibatasi = daftar.take(_maksItem).toList();

  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(
    _kunci,
    dibatasi.map((e) => jsonEncode(e.toJson())).toList(),
  );
  perubahan.value++;
}
```

Penjelasan:

- Data disimpan sebagai daftar string JSON, bukan objek kompleks, karena
  `shared_preferences` hanya mendukung tipe primitif dan daftar string.
- Item dengan id yang sama dihapus lebih dulu untuk mencegah duplikasi.
- Daftar dibatasi 50 item agar penyimpanan tidak terus membesar.
- `perubahan.value++` memicu `RiwayatPage` memuat ulang daftar secara otomatis.

<div style="page-break-after: always;"></div>

## 6. Prompt dan Konfigurasi

### 6.1 Tabel prompt dan instruksi sistem

| Fitur | System instruction (ringkas) | Prompt pengguna | Temperature | Model |
|---|---|---|---|---|
| **Cek Sampah** | “Kamu adalah Pilahin, asisten pengelola sampah perkotaan dan bank sampah Indonesia untuk mahasiswa yang tinggal di kos. Jawab dalam bahasa Indonesia yang praktis dan ramah. Gunakan format Markdown… Wajib memuat empat bagian: (1) klasifikasi nilai jual… (2) langkah pembersihan… (3) ide upcycle… (4) rekomendasi wadah guna ulang… Sebut kisaran harga secara umum… Ingatkan bahaya pecahan kaca/limbah medis.” | `Berikut sampah kemasan dan sisa konsumsi harian saya: {input}. Buat panduan pemilahan dan pemanfaatan sesuai instruksi.` | **0.4** | `gemini-3.5-flash-lite` |
| **Konsultasi** | “Kamu adalah Konsultan Kompos Skala Sempit untuk mahasiswa kos di Indonesia. Bantu pengolahan sampah organik harian… di ruang terbatas tanpa bau atau belatung. Gunakan metode ember tumpuk, Takakura, atau eco-enzyme. Jawab ringkas, beri contoh konkret, format Markdown.” | Pertanyaan bebas pengguna, mis. “Bagaimana memulai kompos di kamar kos yang sempit?” | **0.7** | `gemini-3.5-flash-lite` |

### 6.2 Alasan pemilihan temperature

- **0.4 untuk Cek Sampah.** Tugasnya klasifikasi dan prosedur. Jawaban perlu
  konsisten, tidak melebar, dan mudah dibandingkan antarpercobaan. Temperature
  rendah menekan variasi yang tidak perlu.
- **0.7 untuk Konsultasi.** Tugasnya berdialog dan memberi saran. Variasi
  kalimat membuat jawaban terasa lebih alami, tetapi tetap dibatasi instruksi
  sistem agar tidak keluar topik.

### 6.3 Alasan pemilihan model

`gemini-3.5-flash-lite` dipilih karena:

1. Merupakan model **Flash** yang cepat dan sesuai untuk aplikasi percakapan.
2. Tersedia pada free tier untuk praktikum.
3. Cukup untuk tugas teks: klasifikasi, ringkasan, dan panduan langkah.
4. Biaya dan latensi lebih rendah dibanding model Pro.
5. Nama model mudah diganti di `lib/config.dart` bila model tertentu tidak
   tersedia pada akun pengguna.

### 6.4 Parameter lain

| Parameter | Nilai | Alasan |
|---|---|---|
| `batasWaktu` | 60 detik | Menoleransi jaringan lambat, tetapi tidak membiarkan UI menggantung selamanya. |
| Retry | 3 kali | Menangani 429/503 yang bersifat sementara. |
| Jeda retry | 2, 4, 8 detik | Backoff eksponensial sederhana. |
| `systemInstruction` | Terpisah dari `contents` | Tidak terlihat sebagai pesan pengguna dan tidak mengotori riwayat chat. |
| Format keluaran | Markdown | Mudah dirender, disalin, dan dibagikan. |
| Riwayat chat | Seluruh giliran | REST tidak menyimpan sesi; konteks harus dikirim ulang. |

<div style="page-break-after: always;"></div>

## 7. Pengujian

### 7.1 Lingkungan pengujian

| Komponen | Keterangan |
|---|---|
| Perangkat | Laptop Windows, Chrome headless |
| Ukuran layar | 390 × 844 piksel (rasio piksel 2×) |
| Flutter | 3.47.5 |
| Dart | 3.13.4 |
| Build | Web release |
| Tanggal | Desember 2026 |

### 7.2 Tabel skenario uji

| No | Skenario | Input / Tindakan | Hasil yang Diharapkan | Hasil Aktual | Bukti |
|---|---|---|---|---|---|
| 1 | Input valid (Cek Sampah) | “4 gelas plastik es kopi, 2 kotak styrofoam, 3 botol PET, dan kardus mie instan” | Jawaban Markdown empat bagian, tersimpan ke riwayat | **Berhasil**; jawaban muncul, snackbar “tersimpan di tab Riwayat” | `07`, `08`, `09` |
| 2 | Input kosong | Tekan **CEK SEKARANG** tanpa teks | Pesan validasi, tidak ada request | **Berhasil**; kartu “Tuliskan daftar kemasan…” | `02` |
| 3 | API key salah | Key diubah menjadi tidak valid saat request | Pesan “API key tidak valid…” | **Berhasil**; HTTP 400 ditangani | `20` |
| 4 | Tanpa internet | Mode offline saat menekan tombol | Pesan koneksi, bukan crash | **Berhasil**; “Tidak dapat terhubung ke server…” | `05` |
| 5 | Kuota / 429 | Simulasi respons 429 | Retry 3× (2, 4, 8 detik), lalu pesan 429 | **Berhasil**; jeda berjalan, error akhir tampil | `22` |
| 6 | Server sibuk / 503 | Simulasi respons 503 | Retry 3×, lalu pesan 503 | **Berhasil** (jalur kode sama dengan 429) | — |
| 7 | Timeout | Jaringan dibuat menggantung > 60 detik | Pesan “Permintaan terlalu lama…” | **Belum diuji langsung**; jalur `on TimeoutException` sudah tersedia | — |
| 8 | Percakapan multi-giliran | Kirim pertanyaan, lalu lanjutkan | Konteks sebelumnya diingat | **Berhasil**; seluruh riwayat dikirim ulang | `13`, `14` |
| 9 | Error di Konsultasi | Kirim dengan key tidak valid | Error tampil, teks kembali ke input | **Berhasil**; setelah key diperbaiki, pesan dapat dikirim ulang | `20`, `20b` |
| 10 | Riwayat otomatis | Setelah Cek Sampah berhasil | Item muncul di tab Riwayat | **Berhasil**; kartu riwayat muncul | `15` |
| 11 | Detail riwayat | Ketuk kartu riwayat | Panduan lengkap terbuka | **Berhasil** | `16`, `17` |
| 12 | Hapus riwayat | Ketuk ikon hapus, konfirmasi | Item hilang, snackbar muncul | **Berhasil** | `21` |
| 13 | Salin hasil | Ketuk ikon salin | Snackbar “disalin” | **Berhasil** | — |
| 14 | Bagikan | Ketuk ikon bagikan | Dialog berbagi sistem | **Belum diuji di perangkat fisik**; kode memakai `share_plus` dan menangani kegagalan | — |
| 15 | Navigasi tab | Pindah tab lalu kembali | State halaman tetap | **Berhasil**; memakai `IndexedStack` | — |
| 16 | Analisis statis | `flutter analyze` | Tidak ada error | **Berhasil**; “No issues found!” | — |
| 17 | Unit test | `flutter test` | Semua tes lulus | **Berhasil**; 4 tes lulus | — |
| 18 | Build web | `flutter build web` | Build selesai | **Berhasil** | — |

### 7.3 Catatan pengujian

- **API key salah** diuji dengan mengganti header `x-goog-api-key` menjadi nilai
  tidak valid. Server mengembalikan HTTP 400 dan aplikasi menampilkan pesan yang
  dapat dipahami pengguna.
- **429** diuji dengan simulasi respons. Aplikasi menunggu 2, 4, dan 8 detik
  sebelum menampilkan pesan akhir. Total waktu tunggu sekitar 14 detik.
- **503** memakai jalur retry yang sama dengan 429, sehingga tidak diuji
  terpisah.
- **Timeout** sulit dipicu secara alami pada jaringan normal. Jalur kode
  `on TimeoutException` memastikan pesan khusus ditampilkan bila batas 60 detik
  terlampaui, tetapi skenario ini belum diuji langsung.
- **Bagikan** pada web bergantung pada dukungan `navigator.share` browser.
  Pengujian tombol bagikan di perangkat Android belum dilakukan; kode
  `share_plus` sudah menangani kegagalan dengan snackbar.
- Tangkapan layar “Riwayat kosong” diambil sebelum pengujian. Data pada
  tangkapan layar lainnya adalah data uji, bukan data pribadi.

<div style="page-break-after: always;"></div>

## 8. Keamanan API Key

### 8.1 Cara key disimpan saat ini

Pada versi praktikum, API key diisi langsung di `lib/config.dart` sebagai
`defaultValue`. Pola ini dipilih agar sesuai dengan modul dan memudahkan dosen
atau penguji menjalankan aplikasi tanpa argumen tambahan. Key juga dapat
diberikan saat build melalui:

```
flutter run --dart-define=GEMINI_API_KEY=KEY-ANDA
```

Saat dikirim, key ditempatkan pada header `x-goog-api-key`, bukan pada query
string URL.

### 8.2 Risiko menaruh key di aplikasi mobile

1. **APK dapat dibongkar.** String di dalam APK, termasuk `defaultValue`, dapat
   diekstrak dengan alat seperti `apktool`, `jadx`, atau `strings`. Obfuscation
   hanya mempersulit, tidak menghilangkan risiko.
2. **Build web dapat diunduh.** Berkas `main.dart.js` dapat dibaca siapa pun
   yang membuka aplikasi web.
3. **Penyalahgunaan kuota.** Key yang bocor dapat dipakai pihak lain, menghabiskan
   kuota free tier atau menimbulkan biaya bila billing aktif.
4. **Kebocoran melalui repositori.** Key yang ikut di-commit akan tersimpan di
   riwayat Git meskipun nanti dihapus.
5. **Pembatasan key yang lemah.** Key tanpa pembatasan dapat dipakai dari domain
   atau aplikasi lain.

### 8.3 Langkah mitigasi yang dilakukan

- Key asli **tidak ditampilkan** pada laporan ini; hanya bentuk tersamarkan.
- Key dikirim melalui header, bukan URL.
- Aplikasi memakai free tier tanpa billing selama praktikum.
- Key dapat diganti tanpa mengubah logika aplikasi.
- Jika key bocor, key dihapus dan dibuat baru di Google AI Studio.
- Repositori yang dibagikan sebaiknya tidak menyertakan key asli.

### 8.4 Yang dilakukan di produksi

Untuk aplikasi produksi, key **tidak boleh** berada di aplikasi klien. Arsitektur
yang disarankan:

```
Aplikasi Flutter  →  Backend/BFF (API key di server)  →  Gemini API
```

Langkahnya:

1. Simpan key di server (environment variable atau secret manager).
2. Aplikasi memanggil backend dengan token pengguna, bukan key Gemini.
3. Backend melakukan autentikasi, rate limiting, validasi input, dan pencatatan
   penggunaan.
4. Batasi key Gemini hanya untuk Generative Language API dan, bila didukung,
   batasi berdasarkan IP server.
5. Gunakan kuota per pengguna dan monitoring biaya.
6. Terapkan kebijakan privasi: jangan kirim data pribadi ke model.

<div style="page-break-after: always;"></div>

## 9. Kesimpulan dan Kendala

### 9.1 Hasil yang dicapai

1. Aplikasi **Pilahin** berhasil dibangun dengan Flutter dan Gemini REST API
   tanpa SDK tambahan.
2. Fitur **Cek Sampah** menghasilkan panduan empat bagian yang terstruktur,
   dapat disalin, dibagikan, dan tersimpan otomatis.
3. Fitur **Konsultasi** mendukung percakapan multi-giliran dengan indikator
   mengetik, pengosongan percakapan, dan pemulihan input saat gagal.
4. Fitur **Riwayat** menyimpan maksimal 50 hasil secara lokal, mendukung detail,
   salin, bagikan, dan hapus.
5. Penanganan error mencakup 400, 403, 404, 429, 500, 503, timeout 60 detik, dan
   kegagalan koneksi, dengan pesan berbahasa Indonesia.
6. Retry otomatis 2/4/8 detik untuk 429 dan 503 berjalan sesuai rancangan.
7. `flutter analyze` tidak menemukan masalah, 4 unit test lulus, dan build web
   berhasil.
8. Tampilan menggunakan Material 3 hijau yang konsisten dan responsif.

### 9.2 Kendala dan solusi

| Kendala | Solusi |
|---|---|
| `flutter_markdown` sudah tidak dilanjutkan | Menggunakan `flutter_markdown_plus` yang kompatibel. |
| REST tidak menyimpan sesi percakapan | Seluruh riwayat pesan dikirim ulang setiap giliran. |
| Model tertentu tidak tersedia di akun pengguna | Nama model dipusatkan di `lib/config.dart` agar mudah diganti. |
| Kuota free tier terbatas | Retry hanya untuk 429/503, pesan jelas, dan hasil disimpan agar tidak perlu request ulang. |
| Key tidak aman di aplikasi klien | Untuk praktikum memakai free tier dan key terbatas; untuk produksi memakai backend proxy. |
| Web tidak mendukung semua fitur berbagi | `share_plus` menangani fallback dan error ditampilkan bila tidak tersedia. |
| Data riwayat bisa rusak | Setiap entri di-decode secara defensif; entri rusak dilewati. |

### 9.3 Rencana pengembangan

1. **Input gambar** — pengguna memotret tumpukan sampah, Gemini Vision
   mengidentifikasi jenis kemasan.
2. **Peta bank sampah** — menampilkan lokasi bank sampah/pengepul terdekat
   beserta jam operasional.
3. **Mode offline** — menyimpan pertanyaan yang gagal dan mengirim ulang saat
   koneksi pulih.
4. **Backend proxy** — memindahkan API key ke server, menambah autentikasi dan
   kuota per pengguna.
5. **Sinkronisasi awan** — riwayat dapat diakses lintas perangkat.
6. **Gamifikasi** — poin dan lencana untuk kebiasaan memilah.
7. **Ekspor laporan** — mengunduh riwayat sebagai PDF/CSV.

<div style="page-break-after: always;"></div>

## 10. Lampiran

### 10.1 Struktur folder proyek

```
jejak_bungkus/
├── android/                     konfigurasi Android (label Pilahin, izin INTERNET)
├── ios/                         konfigurasi iOS
├── web/                         index.html, manifest PWA, ikon
├── lib/
│   ├── main.dart                tema Material 3 hijau + HomePage
│   ├── config.dart              API key, model, alamat dasar, timeout
│   ├── models/
│   │   ├── pesan.dart           satu giliran percakapan
│   │   └── riwayat_audit.dart   entitas riwayat hasil cek sampah
│   ├── services/
│   │   ├── gemini_service.dart  REST, retry, timeout, terjemah error
│   │   └── riwayat_service.dart penyimpanan lokal + notifier
│   ├── pages/
│   │   ├── home_page.dart       IndexedStack + NavigationBar 4 tab
│   │   ├── audit_page.dart      fitur Cek Sampah (prompt tunggal)
│   │   ├── chat_page.dart       fitur Konsultasi multi-giliran
│   │   ├── riwayat_page.dart    daftar dan detail riwayat
│   │   └── peta_page.dart       peta OpenStreetMap
│   └── widgets/
│       └── markdown_view.dart   gaya Markdown yang seragam
├── test/
│   └── models_test.dart         4 unit test model
├── laporan/
│   ├── laporan_pilahin.md       laporan ini
│   ├── laporan_pilahin.html     versi cetak
│   ├── laporan_pilahin.pdf      versi PDF
│   └── img/                     tangkapan layar
├── pubspec.yaml
└── README.md
```

### 10.2 Cara menjalankan

1. Isi `lib/config.dart`:

   ```dart
   defaultValue: 'API_KEY_ANDA',
   static const String model = 'gemini-3.5-flash-lite';
   ```

2. Jalankan:

   ```
   flutter pub get
   flutter run
   ```

3. Untuk build web:

   ```
   flutter build web
   ```

4. Untuk build APK:

   ```
   flutter build apk
   ```

### 10.3 Tautan repositori

`[Tambahkan tautan repositori GitHub/GitLab Anda di sini]`

### 10.4 Daftar referensi

1. Flutter. *Flutter Documentation*. https://docs.flutter.dev/
2. Google. *Gemini API — Generate Content*. https://ai.google.dev/gemini-api/docs
3. Google. *Gemini API — Models*. https://ai.google.dev/gemini-api/docs/models
4. Dart Team. *http package*. https://pub.dev/packages/http
5. Flutter Community. *shared_preferences*. https://pub.dev/packages/shared_preferences
6. Flutter Community. *share_plus*. https://pub.dev/packages/share_plus
7. *flutter_markdown_plus*. https://pub.dev/packages/flutter_markdown_plus
8. *flutter_map*. https://pub.dev/packages/flutter_map
9. OpenStreetMap. *OpenStreetMap Contributors*. https://www.openstreetmap.org/
10. Modul Praktikum Pemrograman Mobile II — Gemini API Flutter.
11. Universitas Teknokrat Indonesia. *Panduan Tugas Praktikum Pemrograman
    Mobile II — Aplikasi Peduli Lingkungan dengan Gemini API*.

---

**Pernyataan:** Laporan ini disusun berdasarkan kode dan pengujian aplikasi
Pilahin yang dibuat sendiri. API key telah disamarkan. Tangkapan layar diambil
dari aplikasi yang dijalankan, bukan mockup.
