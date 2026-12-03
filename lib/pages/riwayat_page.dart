import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../models/riwayat_audit.dart';
import '../services/riwayat_service.dart';
import '../widgets/markdown_view.dart';

/// Fitur pendukung: daftar hasil cek sampah yang tersimpan di perangkat.
class RiwayatPage extends StatefulWidget {
  const RiwayatPage({super.key});

  @override
  State<RiwayatPage> createState() => _RiwayatPageState();
}

class _RiwayatPageState extends State<RiwayatPage> {
  List<RiwayatAudit> _daftar = const [];
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    RiwayatService.instance.perubahan.addListener(_muatUlang);
    _muatUlang();
  }

  @override
  void dispose() {
    RiwayatService.instance.perubahan.removeListener(_muatUlang);
    super.dispose();
  }

  Future<void> _muatUlang() async {
    try {
      final data = await RiwayatService.instance.muat();
      if (!mounted) return;
      setState(() {
        _daftar = data;
        _memuat = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _daftar = const [];
        _memuat = false;
      });
    }
  }

  Future<void> _hapus(RiwayatAudit item) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus riwayat?'),
        content: const Text(
          'Hasil cek sampah ini akan dihapus dari perangkat. Tindakan ini tidak '
          'dapat dibatalkan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya != true) return;

    await RiwayatService.instance.hapus(item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Riwayat cek sampah dihapus.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _bukaDetail(RiwayatAudit item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => RiwayatDetailPage(item: item)),
    );
  }

  Widget _kosong(ThemeData tema) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.history, size: 56, color: tema.colorScheme.outline),
            const SizedBox(height: 12),
            Text(
              'Belum ada riwayat cek sampah.',
              style: tema.textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Hasil cek sampah dari tab Cek Sampah akan tersimpan otomatis di sini.',
              textAlign: TextAlign.center,
              style: tema.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    if (_memuat) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_daftar.isEmpty) {
      return _kosong(tema);
    }

    return RefreshIndicator(
      onRefresh: _muatUlang,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(12),
        itemCount: _daftar.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 4, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Riwayat cek sampah',
                      style: tema.textTheme.titleMedium,
                    ),
                  ),
                  Text(
                    '${_daftar.length} hasil',
                    style: tema.textTheme.bodySmall,
                  ),
                ],
              ),
            );
          }

          final item = _daftar[i - 1];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: ListTile(
              onTap: () => _bukaDetail(item),
              leading: CircleAvatar(
                backgroundColor: tema.colorScheme.secondaryContainer,
                foregroundColor: tema.colorScheme.onSecondaryContainer,
                child: const Icon(Icons.recycling),
              ),
              title: Text(
                item.masukan,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              subtitle: Text(formatWaktu(item.waktu)),
              trailing: IconButton(
                tooltip: 'Hapus',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _hapus(item),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Halaman baca satu hasil cek sampah yang tersimpan.
class RiwayatDetailPage extends StatelessWidget {
  const RiwayatDetailPage({super.key, required this.item});

  final RiwayatAudit item;

  Future<void> _salin(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: item.hasil));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hasil cek sampah disalin.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Future<void> _bagikan(BuildContext context) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: item.hasil, subject: 'Hasil Cek Sampah Pilahin'),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Fitur bagikan tidak tersedia.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail cek sampah'),
        actions: [
          IconButton(
            tooltip: 'Salin hasil',
            onPressed: () => _salin(context),
            icon: const Icon(Icons.copy),
          ),
          IconButton(
            tooltip: 'Bagikan',
            onPressed: () => _bagikan(context),
            icon: const Icon(Icons.share),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            formatWaktu(item.waktu),
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.outline,
            ),
          ),
          const SizedBox(height: 16),
          Text('Kemasan yang dicatat', style: tema.textTheme.titleSmall),
          const SizedBox(height: 6),
          Card(
            color: tema.colorScheme.surfaceContainerHighest,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: SelectableText(item.masukan),
            ),
          ),
          const SizedBox(height: 16),
          Text('Panduan dari Pilahin', style: tema.textTheme.titleSmall),
          const SizedBox(height: 8),
          MarkdownView(data: item.hasil),
          const SizedBox(height: 24),
          Text(
            'Tersimpan lokal di perangkat ini.',
            textAlign: TextAlign.center,
            style: tema.textTheme.bodySmall?.copyWith(
              color: tema.colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}

String formatWaktu(DateTime waktu) {
  const namaBulan = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  final w = waktu.toLocal();
  String dua(int nilai) => nilai.toString().padLeft(2, '0');
  return '${dua(w.day)} ${namaBulan[w.month - 1]} ${w.year} '
      'pukul ${dua(w.hour)}.${dua(w.minute)}';
}
