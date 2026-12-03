import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/pesan.dart';

/// Error dengan pesan yang sudah siap ditampilkan ke pengguna.
class GeminiException implements Exception {
  final String pesan;
  final int? kodeHttp;

  GeminiException(this.pesan, {this.kodeHttp});

  @override
  String toString() => pesan;
}

/// Satu-satunya kelas yang berkomunikasi dengan Gemini API lewat REST.
class GeminiService {
  static const int _maksPercobaanUlang = 3;
  static const List<Duration> _jedaPercobaanUlang = [
    Duration(seconds: 2),
    Duration(seconds: 4),
    Duration(seconds: 8),
  ];

  final http.Client _klien;

  GeminiService({http.Client? klien}) : _klien = klien ?? http.Client();

  void tutup() => _klien.close();

  /// Kirim riwayat percakapan dan kembalikan teks jawaban model.
  ///
  /// Status 429 (kuota habis) dan 503 (server sibuk) dicoba ulang otomatis
  /// maksimal tiga kali dengan jeda 2, 4, dan 8 detik.
  Future<String> kirim(
    List<Pesan> riwayat, {
    String? instruksi,
    double suhu = 0.7,
  }) async {
    _pastikanKonfigurasi();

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
    var percobaanUlang = 0;

    while (true) {
      final http.Response res;
      try {
        res = await _klien
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                // Key dikirim lewat header, bukan URL, agar tidak tercatat
                // di log alamat.
                'x-goog-api-key': GeminiConfig.apiKey,
              },
              body: isiPermintaan,
            )
            .timeout(GeminiConfig.batasWaktu);
      } on TimeoutException {
        throw GeminiException('Permintaan terlalu lama. Coba lagi.');
      } on http.ClientException {
        throw GeminiException(
          'Tidak dapat terhubung ke server. Periksa koneksi internet.',
        );
      }

      // utf8.decode agar huruf non-ASCII terbaca benar.
      final dynamic data = _urai(utf8.decode(res.bodyBytes));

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
    }
  }

  void _pastikanKonfigurasi() {
    if (GeminiConfig.apiKeyBelumDiisi) {
      throw GeminiException(
        'API key Gemini belum diisi. Jalankan aplikasi dengan '
        '--dart-define=GEMINI_API_KEY=KEY-ANDA atau isi lib/config.dart.',
      );
    }
    if (GeminiConfig.modelBelumDiisi) {
      throw GeminiException(
        'Nama model Gemini belum diisi. Atur GeminiConfig.model di '
        'lib/config.dart.',
      );
    }
  }

  dynamic _urai(String teks) {
    try {
      return jsonDecode(teks);
    } catch (_) {
      return null;
    }
  }

  String? _pesanError(dynamic data) {
    if (data is! Map) return null;
    final error = data['error'];
    if (error is! Map) return null;
    final message = error['message'];
    return message?.toString();
  }

  /// Ambil teks jawaban dari respons yang berhasil.
  String _ambilTeks(dynamic data) {
    if (data is! Map) {
      throw GeminiException('Respons server tidak dapat dibaca.');
    }

    final kandidat = data['candidates'];
    if (kandidat is! List || kandidat.isEmpty) {
      final umpanBalik = data['promptFeedback'];
      final blok = umpanBalik is Map ? umpanBalik['blockReason'] : null;
      throw GeminiException(
        blok != null
            ? 'Prompt ditolak oleh filter keamanan ($blok).'
            : 'Model tidak mengembalikan jawaban.',
      );
    }

    final kandidatPertama = kandidat[0];
    if (kandidatPertama is! Map) {
      throw GeminiException('Respons server tidak dapat dibaca.');
    }

    final konten = kandidatPertama['content'];
    final parts = konten is Map ? konten['parts'] : null;
    final teks = parts is List
        ? parts.map<String>((p) {
            if (p is Map) return (p['text'] ?? '').toString();
            return '';
          }).join()
        : '';

    if (teks.trim().isEmpty) {
      final alasan = kandidatPertama['finishReason'] ?? 'tidak diketahui';
      throw GeminiException('Jawaban kosong (finishReason: $alasan).');
    }

    return teks.trim();
  }

  /// Terjemahkan kode HTTP menjadi pesan bahasa Indonesia.
  static String _terjemah(int kode, String asli) {
    if (asli.toLowerCase().contains('api key')) {
      return 'API key tidak valid atau belum diisi (kode $kode).';
    }
    switch (kode) {
      case 400:
        return 'Permintaan tidak valid (400): $asli';
      case 403:
        return 'Akses ditolak (403). Periksa izin API key Anda.';
      case 404:
        return 'Model tidak ditemukan (404). Periksa nama model di config.dart.';
      case 429:
        return 'Batas permintaan terlampaui (429). Tunggu sebentar, coba lagi.';
      case 500:
      case 503:
        return 'Server Gemini sedang sibuk ($kode). Coba lagi nanti.';
      default:
        return 'Kesalahan server ($kode): $asli';
    }
  }
}
