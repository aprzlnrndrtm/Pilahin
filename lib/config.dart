/// Konfigurasi pusat Pilahin.
///
/// ============================================================
/// ISI API KEY DAN NAMA MODEL DI SINI (sama seperti modul).
/// ============================================================
///
/// Cukup ganti dua nilai bertanda "ganti" di bawah, lalu jalankan
/// `flutter run`. Cara alternatif: biarkan nilai pengganti dan berikan
/// API key lewat `--dart-define=GEMINI_API_KEY=KEY-ANDA`.
class GeminiConfig {
  static const String apiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    // GANTI dengan API key Anda, biasanya diawali AIza...
    defaultValue: 'GANTI-DENGAN-API-KEY',
  );

  /// GANTI dengan nama model yang Anda pakai, mis. 'gemini-...-flash'.
  static const String model = 'gemini-3.5-flash-lite';

  static const String alamatDasar =
      'https://generativelanguage.googleapis.com/v1beta/models';

  static const Duration batasWaktu = Duration(seconds: 60);

  static bool get apiKeyBelumDiisi =>
      apiKey.trim().isEmpty || apiKey.startsWith('GANTI');

  static bool get modelBelumDiisi =>
      model.trim().isEmpty || model.startsWith('GANTI');
}
