import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/pesan.dart';
import '../models/riwayat_audit.dart';
import '../services/gemini_service.dart';
import '../services/riwayat_service.dart';
import '../widgets/markdown_view.dart';

/// Fitur 1: cek sampah kemasan dan sisa konsumsi harian (prompt tunggal).
class AuditPage extends StatefulWidget {
  const AuditPage({super.key});

  @override
  State<AuditPage> createState() => _AuditPageState();
}

class _AuditPageState extends State<AuditPage> {
  static const String _instruksi =
      'Kamu adalah Pilahin, asisten pengelola sampah perkotaan dan bank sampah Indonesia '
      'untuk mahasiswa yang tinggal di kos. Jawab dalam bahasa Indonesia yang praktis dan ramah. '
      'Gunakan format Markdown yang rapi dengan subjudul dan daftar bernomor. '
      'Wajib memuat empat bagian: '
      '(1) Klasifikasi nilai jual: mana yang layak disetor ke bank sampah atau pengepul dan mana yang residu; '
      '(2) langkah pembersihan singkat agar kemasan tidak berbau dan tidak ditolak pengepul; '
      '(3) ide pemanfaatan ulang (upcycle) praktis untuk kebutuhan kos; '
      '(4) rekomendasi alternatif wadah guna ulang untuk pembelian berikutnya. '
      'Sebut kisaran harga secara umum bila perlu, jangan mengarang harga pasti. '
      'Ingatkan pengguna untuk berhati-hati bila ada item berbahaya seperti pecahan kaca atau limbah medis.';

  final _service = GeminiService();
  final _input = TextEditingController();

  bool _memuat = false;
  String? _hasil;
  String? _galat;

  @override
  void dispose() {
    _input.dispose();
    _service.tutup();
    super.dispose();
  }

  Future<void> _proses() async {
    final masukan = _input.text.trim();
    if (masukan.isEmpty) {
      setState(
        () => _galat =
            'Tuliskan daftar kemasan atau sisa makanan terlebih dahulu.',
      );
      return;
    }

    FocusScope.of(context).unfocus();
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
            teks:
                'Berikut sampah kemasan dan sisa konsumsi harian saya:\n'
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

  Future<void> _simpanRiwayat(String masukan, String hasil) async {
    try {
      await RiwayatService.instance.tambah(
        RiwayatAudit.baru(masukan: masukan, hasil: hasil),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hasil cek sampah tersimpan di tab Riwayat.'),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Hasil tampil, tetapi gagal disimpan ke riwayat lokal.',
          ),
        ),
      );
    }
  }

  Future<void> _salin() async {
    final hasil = _hasil;
    if (hasil == null) return;
    await Clipboard.setData(ClipboardData(text: hasil));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hasil cek sampah disalin.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _bagikan() async {
    final hasil = _hasil;
    if (hasil == null) return;
    try {
      await SharePlus.instance.share(
        ShareParams(text: hasil, subject: 'Hasil Cek Sampah Pilahin'),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fitur bagikan tidak tersedia.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Cek sampah & daur ulang', style: tema.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(
          'Catat kemasan dan sisa konsumsi harian, lalu dapatkan panduan '
          'pemilahan, pembersihan, dan ide upcycle.',
          style: tema.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _input,
          maxLines: 4,
          enabled: !_memuat,
          textInputAction: TextInputAction.newline,
          decoration: const InputDecoration(
            labelText: 'Daftar kemasan atau sisa konsumsi',
            hintText:
                'Mis. 4 gelas plastik es kopi, 2 kotak styrofoam, '
                'dan kardus mie instan',
            border: OutlineInputBorder(),
            alignLabelWithHint: true,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Semakin jelas jenis dan jumlahnya, semakin tepat saran yang diberikan.',
          style: tema.textTheme.bodySmall?.copyWith(
            color: tema.colorScheme.outline,
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _memuat ? null : _proses,
          icon: _memuat
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.auto_awesome),
          label: Text(_memuat ? 'MENGANALISIS...' : 'CEK SEKARANG'),
        ),
        const SizedBox(height: 16),
        if (_galat != null)
          Card(
            color: tema.colorScheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline,
                    color: tema.colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _galat!,
                      style: TextStyle(
                        color: tema.colorScheme.onErrorContainer,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (_hasil != null)
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.eco, color: tema.colorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Hasil cek sampah',
                          style: tema.textTheme.titleSmall,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Salin hasil',
                        onPressed: _salin,
                        icon: const Icon(Icons.copy),
                      ),
                      IconButton(
                        tooltip: 'Bagikan',
                        onPressed: _bagikan,
                        icon: const Icon(Icons.share),
                      ),
                    ],
                  ),
                  const Divider(),
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: MarkdownView(data: _hasil!),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tersimpan otomatis di tab Riwayat.',
                    style: tema.textTheme.bodySmall?.copyWith(
                      color: tema.colorScheme.outline,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 16),
        Card(
          color: tema.colorScheme.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.privacy_tip_outlined,
                  size: 20,
                  color: tema.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Jangan memasukkan data pribadi, alamat lengkap, atau '
                    'informasi sensitif ke dalam prompt. Pada free tier, data '
                    'yang dikirim dapat dipakai Google untuk meningkatkan produk.',
                    style: tema.textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
