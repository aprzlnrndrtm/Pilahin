/// Satu hasil cek sampah kemasan yang disimpan secara lokal di perangkat.
class RiwayatAudit {
  final String id;
  final String masukan;
  final String hasil;
  final DateTime waktu;

  const RiwayatAudit({
    required this.id,
    required this.masukan,
    required this.hasil,
    required this.waktu,
  });

  factory RiwayatAudit.baru({required String masukan, required String hasil}) {
    final sekarang = DateTime.now();
    return RiwayatAudit(
      id: '${sekarang.microsecondsSinceEpoch}',
      masukan: masukan,
      hasil: hasil,
      waktu: sekarang,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'masukan': masukan,
    'hasil': hasil,
    'waktu': waktu.toIso8601String(),
  };

  factory RiwayatAudit.fromJson(Map<String, dynamic> json) {
    return RiwayatAudit(
      id: (json['id'] ?? '').toString(),
      masukan: (json['masukan'] ?? '').toString(),
      hasil: (json['hasil'] ?? '').toString(),
      waktu:
          DateTime.tryParse((json['waktu'] ?? '').toString()) ?? DateTime.now(),
    );
  }
}
