import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

/// Menampilkan teks Markdown dengan gaya yang seragam di seluruh aplikasi.
class MarkdownView extends StatelessWidget {
  const MarkdownView({super.key, required this.data});

  final String data;

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final dasar = MarkdownStyleSheet.fromTheme(tema);
    final gaya = dasar.copyWith(
      p: tema.textTheme.bodyMedium?.copyWith(height: 1.5),
      h1: tema.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      h2: tema.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
      h3: tema.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
      strong: const TextStyle(fontWeight: FontWeight.w700),
      em: const TextStyle(fontStyle: FontStyle.italic),
      listBullet: tema.textTheme.bodyMedium,
      code: tema.textTheme.bodySmall?.copyWith(
        fontFamily: 'monospace',
        backgroundColor: tema.colorScheme.surfaceContainerHighest,
      ),
      codeblockDecoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      codeblockPadding: const EdgeInsets.all(12),
      blockquoteDecoration: BoxDecoration(
        color: tema.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      blockquotePadding: const EdgeInsets.all(12),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(color: tema.dividerColor)),
      ),
    );

    return MarkdownBody(data: data, selectable: true, styleSheet: gaya);
  }
}
