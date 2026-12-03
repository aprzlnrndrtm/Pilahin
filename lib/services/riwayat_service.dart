import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/riwayat_audit.dart';

/// Penyimpanan lokal riwayat cek sampah memakai shared_preferences.
///
/// [perubahan] memberi tahu halaman Riwayat agar memuat ulang daftar
/// setelah ada item baru atau item yang dihapus.
class RiwayatService {
  RiwayatService._();

  static final RiwayatService instance = RiwayatService._();

  static const String _kunci = 'riwayat_audit_jejak_bungkus';
  static const int _maksItem = 50;

  final ValueNotifier<int> perubahan = ValueNotifier<int>(0);

  Future<List<RiwayatAudit>> muat() async {
    final prefs = await SharedPreferences.getInstance();
    final mentah = prefs.getStringList(_kunci) ?? const <String>[];
    final hasil = <RiwayatAudit>[];

    for (final teks in mentah) {
      try {
        final data = jsonDecode(teks);
        if (data is Map<String, dynamic>) {
          hasil.add(RiwayatAudit.fromJson(data));
        }
      } catch (_) {
        // Lewati entri yang rusak agar riwayat lain tetap bisa dibuka.
      }
    }

    hasil.sort((a, b) => b.waktu.compareTo(a.waktu));
    return hasil;
  }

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

  Future<void> hapus(String id) async {
    final daftar = await muat();
    daftar.removeWhere((e) => e.id == id);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _kunci,
      daftar.map((e) => jsonEncode(e.toJson())).toList(),
    );
    perubahan.value++;
  }
}
