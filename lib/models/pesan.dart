/// Satu giliran percakapan dengan model Gemini.
class Pesan {
  /// 'user' atau 'model' (harus persis sesuai kebutuhan API).
  final String peran;
  final String teks;

  /// true = pesan error lokal, hanya tampil di layar dan tidak dikirim
  /// kembali sebagai riwayat percakapan.
  final bool galat;

  const Pesan({required this.peran, required this.teks, this.galat = false});

  bool get dariPengguna => peran == 'user';

  /// Objek Pesan -> satu elemen "contents" pada JSON permintaan.
  Map<String, dynamic> toJson() => {
    'role': peran,
    'parts': [
      {'text': teks},
    ],
  };
}
