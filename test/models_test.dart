import 'package:flutter_test/flutter_test.dart';
import 'package:jejak_bungkus/models/pesan.dart';
import 'package:jejak_bungkus/models/riwayat_audit.dart';

void main() {
  group('Pesan', () {
    test('toJson menghasilkan struktur contents Gemini', () {
      const pesan = Pesan(peran: 'user', teks: 'Halo');

      expect(pesan.dariPengguna, isTrue);
      expect(pesan.toJson(), {
        'role': 'user',
        'parts': [
          {'text': 'Halo'},
        ],
      });
    });

    test('pesan model dan pesan galat tetap punya peran yang benar', () {
      const pesan = Pesan(peran: 'model', teks: 'Gagal', galat: true);

      expect(pesan.dariPengguna, isFalse);
      expect(pesan.galat, isTrue);
      expect(pesan.toJson()['role'], 'model');
    });
  });

  group('RiwayatAudit', () {
    test('serialisasi dan deserialisasi mempertahankan isi', () {
      final asli = RiwayatAudit(
        id: '1',
        masukan: '4 gelas plastik',
        hasil: '**Layak setor**',
        waktu: DateTime(2026, 12, 1, 9, 30),
      );

      final salinan = RiwayatAudit.fromJson(asli.toJson());

      expect(salinan.id, asli.id);
      expect(salinan.masukan, asli.masukan);
      expect(salinan.hasil, asli.hasil);
      expect(salinan.waktu, asli.waktu);
    });

    test('RiwayatAudit.baru mengisi id dan waktu', () {
      final item = RiwayatAudit.baru(masukan: 'kardus', hasil: 'residu');

      expect(item.id, isNotEmpty);
      expect(item.masukan, 'kardus');
      expect(item.hasil, 'residu');
      expect(item.waktu, isA<DateTime>());
    });
  });
}
