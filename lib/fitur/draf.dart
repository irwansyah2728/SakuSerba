import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Kumpulan kotak isian yang isinya otomatis tersimpan.
class Draf {
  Draf(this.prefs, this.kunci) {
    _muat();
  }
  final SharedPreferences prefs;
  String kunci;
  Map<String, dynamic> _awal = {};
  final _isian = <String, TextEditingController>{};

  /// Kalau dokumennya sudah dibuat, form mulai kosong lagi. Isian lama
  /// disimpan supaya bisa dikembalikan.
  void _muat() {
    if (prefs.getBool('${kunci}_selesai') ?? false) {
      prefs.remove('${kunci}_selesai');
      final lama = prefs.getString(kunci);
      if (lama != null) prefs.setString('${kunci}_lama', lama);
      prefs.remove(kunci);
    }
    final s = prefs.getString(kunci);
    _awal = s == null ? {} : jsonDecode(s) as Map<String, dynamic>;
  }

  void _tampilkan() {
    for (final e in _isian.entries) {
      e.value.text = _awal[e.key] as String? ?? '';
    }
  }

  /// Dipanggil setelah PDF atau Word dibuat.
  void selesai() => prefs.setBool('${kunci}_selesai', true);

  /// Isian diubah lagi, jadi belum selesai.
  void diubah() {
    prefs.remove('${kunci}_selesai');
    simpan();
  }

  void kosongkan() {
    simpan();
    // form kosong tidak boleh menimpa isian lama
    if (_awal.values.any((v) => '$v'.trim().isNotEmpty)) {
      prefs.setString('${kunci}_lama', jsonEncode(_awal));
    }
    prefs.remove(kunci);
    prefs.remove('${kunci}_selesai');
    _awal = {};
    _tampilkan();
  }

  void kembalikan() {
    final s = prefs.getString('${kunci}_lama');
    if (s == null) return;
    _awal = jsonDecode(s) as Map<String, dynamic>;
    prefs.setString(kunci, s);
    prefs.remove('${kunci}_selesai');
    _tampilkan();
  }

  /// Tombol "Kosongkan" dan "Kembalikan isian lama" di atas form.
  Widget tombol(VoidCallback segar) => Wrap(
        alignment: WrapAlignment.end,
        spacing: 8,
        children: [
          if (prefs.getString('${kunci}_lama') != null)
            TextButton.icon(
              onPressed: () {
                kembalikan();
                segar();
              },
              icon: const Icon(Icons.restore_rounded),
              label: const Text('Kembalikan isian lama'),
            ),
          TextButton.icon(
            onPressed: () {
              kosongkan();
              segar();
            },
            icon: const Icon(Icons.cleaning_services_rounded),
            label: const Text('Kosongkan'),
          ),
        ],
      );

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
    _muat();
    _tampilkan();
  }

  Widget isian(String nama, String label, {int baris = 1}) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextField(
          controller: this[nama],
          minLines: baris,
          maxLines: baris == 1 ? 1 : 14,
          onChanged: (_) => diubah(),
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
