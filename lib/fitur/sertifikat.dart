import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class Sertifikat extends StatefulWidget {
  const Sertifikat({super.key});

  @override
  State<Sertifikat> createState() => _SertifikatState();
}

class _SertifikatState extends State<Sertifikat> {
  final judul = TextEditingController(text: 'SERTIFIKAT');
  final acara = TextEditingController();
  final nama = TextEditingController();

  @override
  void dispose() {
    judul.dispose();
    acara.dispose();
    nama.dispose();
    super.dispose();
  }

  void buat() {
    final daftar = nama.text
        .split('\n')
        .map((n) => n.trim())
        .where((n) => n.isNotEmpty)
        .toList();
    if (daftar.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi minimal satu nama')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Pratinjau')),
          body: PdfPreview(
            pdfFileName: 'sertifikat.pdf',
            build: (_) => susunPdf(daftar),
          ),
        ),
      ),
    );
  }

  Future<Uint8List> susunPdf(List<String> daftar) async {
    final doc = pw.Document();
    for (final n in daftar) {
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          build: (_) => pw.Container(
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.amber800, width: 8),
            ),
            padding: const pw.EdgeInsets.all(32),
            child: pw.Center(
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  pw.Text(judul.text,
                      style: pw.TextStyle(
                          fontSize: 44, fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 24),
                  pw.Text('Diberikan kepada',
                      style: const pw.TextStyle(fontSize: 16)),
                  pw.SizedBox(height: 16),
                  pw.Text(n, style: const pw.TextStyle(fontSize: 34)),
                  pw.SizedBox(height: 24),
                  pw.Text(acara.text,
                      textAlign: pw.TextAlign.center,
                      style: const pw.TextStyle(fontSize: 16)),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return doc.save();
  }

  Widget isian(TextEditingController c, String label, IconData ikon,
      {int baris = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: c,
        minLines: baris,
        maxLines: baris == 1 ? 1 : 10,
        decoration: InputDecoration(labelText: label, prefixIcon: Icon(ikon)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Sertifikat')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            isian(judul, 'Judul', Icons.title_rounded),
            isian(acara, 'Keterangan / acara', Icons.event_rounded),
            isian(nama, 'Nama penerima (satu baris satu nama)',
                Icons.group_rounded,
                baris: 4),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: buat,
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: const Text('Buat PDF'),
            ),
          ],
        ),
      ),
    );
  }
}
