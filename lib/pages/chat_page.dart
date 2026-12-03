import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/pesan.dart';
import '../services/gemini_service.dart';
import '../widgets/markdown_view.dart';

/// Fitur 2: konsultasi kompos skala kos (percakapan multi-giliran).
class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  static const String _instruksi =
      'Kamu adalah Konsultan Kompos Skala Sempit untuk mahasiswa kos di Indonesia. '
      'Bantu pengolahan sampah organik harian seperti sisa nasi, kulit buah, ampas kopi, dan potongan sayur '
      'di ruang terbatas tanpa menimbulkan bau menyengat atau belatung. '
      'Gunakan metode praktis seperti ember tumpuk, keranjang Takakura, atau eco-enzyme. '
      'Jawab dalam bahasa Indonesia yang ringkas dan beri contoh konkret bila perlu. '
      'Gunakan format Markdown yang rapi dengan subjudul dan daftar bernomor.';

  final _service = GeminiService();
  final _input = TextEditingController();
  final _gulir = ScrollController();
  final List<Pesan> _pesan = [];

  bool _menunggu = false;

  @override
  void dispose() {
    _input.dispose();
    _gulir.dispose();
    _service.tutup();
    super.dispose();
  }

  void _keBawah() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_gulir.hasClients) return;
      _gulir.animateTo(
        _gulir.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _kirim() async {
    final teks = _input.text.trim();
    if (teks.isEmpty || _menunggu) return;

    _input.clear();
    setState(() {
      _pesan.add(Pesan(peran: 'user', teks: teks));
      _menunggu = true;
    });
    _keBawah();

    try {
      // Kirim seluruh riwayat, tanpa pesan error lokal. Urutan peran
      // user dan model tetap bergantian.
      final riwayat = _pesan.where((p) => !p.galat).toList();
      final jawab = await _service.kirim(
        riwayat,
        instruksi: _instruksi,
        suhu: 0.7,
      );
      if (!mounted) return;
      setState(() => _pesan.add(Pesan(peran: 'model', teks: jawab)));
    } on GeminiException catch (e) {
      if (!mounted) return;
      setState(() {
        // Keluarkan pesan user yang gagal agar riwayat tetap valid.
        if (_pesan.isNotEmpty && _pesan.last.dariPengguna) {
          _pesan.removeLast();
        }
        _pesan.add(Pesan(peran: 'model', teks: e.pesan, galat: true));
      });
      _input.text = teks; // kembalikan agar bisa dikirim ulang
    } finally {
      if (mounted) setState(() => _menunggu = false);
    }
    _keBawah();
  }

  Future<void> _percakapanBaru() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Percakapan baru?'),
        content: const Text(
          'Riwayat percakapan di layar ini akan dihapus dari tampilan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Mulai baru'),
          ),
        ],
      ),
    );
    if (ya != true || !mounted) return;
    setState(() {
      _pesan.clear();
      _input.clear();
    });
  }

  Future<void> _salinPesan(String teks) async {
    await Clipboard.setData(ClipboardData(text: teks));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Jawaban disalin.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  Widget _bilahAtas(ThemeData tema) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 8, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Konsultasi kompos', style: tema.textTheme.titleMedium),
                Text(
                  'Solusi sampah organik di ruang kos terbatas',
                  style: tema.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          TextButton.icon(
            onPressed: _pesan.isEmpty ? null : _percakapanBaru,
            icon: const Icon(Icons.add_comment_outlined, size: 18),
            label: const Text('Percakapan baru'),
          ),
        ],
      ),
    );
  }

  Widget _kosong(ThemeData tema) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(Icons.compost, size: 56, color: tema.colorScheme.primary),
        const SizedBox(height: 12),
        Text(
          'Tanyakan seputar kompos skala kos.',
          textAlign: TextAlign.center,
          style: tema.textTheme.titleSmall,
        ),
        const SizedBox(height: 4),
        Text(
          'Contoh pertanyaan:',
          textAlign: TextAlign.center,
          style: tema.textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _saran('Bagaimana memulai kompos di kamar kos?'),
            _saran('Ampas kopi bisa diapakan?'),
            _saran('Cara mencegah belatung di ember kompos'),
          ],
        ),
        const SizedBox(height: 20),
        Text(
          'Jangan kirim data pribadi atau informasi sensitif ke dalam prompt.',
          textAlign: TextAlign.center,
          style: tema.textTheme.bodySmall?.copyWith(
            color: tema.colorScheme.outline,
          ),
        ),
      ],
    );
  }

  Widget _saran(String teks) {
    return ActionChip(
      label: Text(teks),
      onPressed: () {
        _input.text = teks;
        _input.selection = TextSelection.collapsed(offset: teks.length);
      },
    );
  }

  Widget _indikatorMengetik(ThemeData tema) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: tema.colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              height: 12,
              width: 12,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 8),
            Text('Pilahin sedang mengetik...', style: tema.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }

  Widget _gelembung(Pesan p) {
    final tema = Theme.of(context);
    final skema = tema.colorScheme;
    final warna = p.galat
        ? skema.errorContainer
        : (p.dariPengguna
              ? skema.primaryContainer
              : skema.surfaceContainerHighest);
    final warnaTeks = p.galat
        ? skema.onErrorContainer
        : (p.dariPengguna ? skema.onPrimaryContainer : skema.onSurface);

    return Align(
      alignment: p.dariPengguna ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
        decoration: BoxDecoration(
          color: warna,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 4, top: 2),
              child: p.dariPengguna
                  ? SelectableText(
                      p.teks,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: warnaTeks,
                      ),
                    )
                  : p.galat
                  ? Text(
                      p.teks,
                      style: tema.textTheme.bodyMedium?.copyWith(
                        color: warnaTeks,
                      ),
                    )
                  : MarkdownView(data: p.teks),
            ),
            if (!p.dariPengguna && !p.galat)
              Align(
                alignment: Alignment.centerRight,
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Salin jawaban',
                  onPressed: () => _salinPesan(p.teks),
                  icon: const Icon(Icons.copy, size: 16),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Column(
      children: [
        _bilahAtas(tema),
        const Divider(height: 1),
        Expanded(
          child: _pesan.isEmpty && !_menunggu
              ? _kosong(tema)
              : ListView.builder(
                  controller: _gulir,
                  padding: const EdgeInsets.all(12),
                  itemCount: _pesan.length + (_menunggu ? 1 : 0),
                  itemBuilder: (context, i) {
                    if (i == _pesan.length) {
                      return _indikatorMengetik(tema);
                    }
                    return _gelembung(_pesan[i]);
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 8, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    minLines: 1,
                    maxLines: 4,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _kirim(),
                    decoration: const InputDecoration(
                      hintText: 'Ketik pesan',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                IconButton.filled(
                  tooltip: 'Kirim',
                  onPressed: _menunggu ? null : _kirim,
                  icon: const Icon(Icons.send),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
