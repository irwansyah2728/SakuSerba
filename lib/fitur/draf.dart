import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kumpulan kotak isian yang isinya otomatis tersimpan.
class Draf {
  Draf(this.prefs, this.kunci) {
    final s = prefs.getString(kunci);
    if (s != null) _awal = jsonDecode(s) as Map<String, dynamic>;
  }
  final SharedPreferences prefs;
  String kunci;
  Map<String, dynamic> _awal = {};
  final _isian = <String, TextEditingController>{};

  TextEditingController operator [](String nama) => _isian.putIfAbsent(
        nama,
        () => TextEditingController(text: _awal[nama] as String? ?? ''),
      );

  String teks(String nama) => this[nama].text.trim();

  void simpan() {
    _awal = {..._awal, for (final e in _isian.entries) e.key: e.value.text};
    prefs.setString(kunci, jsonEncode(_awal));
  }

  /// Pindah ke draf lain. Isi draf sekarang disimpan dulu.
  void ganti(String kunciBaru) {
    simpan();
    kunci = kunciBaru;
    final s = prefs.getString(kunci);
    _awal = s == null ? {} : jsonDecode(s) as Map<String, dynamic>;
    for (final e in _isian.entries) {
      e.value.text = _awal[e.key] as String? ?? '';
    }
  }

  Widget isian(String nama, String label, {int baris = 1}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: this[nama],
          minLines: baris,
          maxLines: baris == 1 ? 1 : 14,
          onChanged: (_) => simpan(),
          decoration: InputDecoration(
              labelText: label, alignLabelWithHint: baris > 1),
        ),
      );

  void dispose() {
    for (final c in _isian.values) {
      c.dispose();
    }
  }
}
