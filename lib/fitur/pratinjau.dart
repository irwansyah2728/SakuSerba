import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

/// Halaman pratinjau PDF, bisa dicetak atau dibagikan.
void bukaPratinjau(
  BuildContext context,
  String namaFile,
  Future<Uint8List> Function() susun,
) {
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Pratinjau')),
        body: PdfPreview(pdfFileName: namaFile, build: (_) => susun()),
      ),
    ),
  );
}

void pesanSingkat(BuildContext context, String teks) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
}

const namaBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', //
  'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

String tanggalPanjang(DateTime d) =>
    '${d.day} ${namaBulan[d.month - 1]} ${d.year}';

int angka(String s) => int.tryParse(s.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

/// Font bawaan PDF hanya mengenal huruf Latin, jadi tanda khusus diganti.
String bersih(String s) => s
    .replaceAll(RegExp('[\u2018\u2019]'), "'")
    .replaceAll(RegExp('[\u201C\u201D]'), '"')
    .replaceAll(RegExp('[\u2010-\u2015\u2212]'), '-')
    .replaceAll(RegExp('[\u00A0\u202F\u2009]'), ' ')
    .replaceAll('\u2022', '-')
    .replaceAll('\u2026', '...')
    .replaceAll(RegExp('[^\n\x20-\xFF]'), '');
