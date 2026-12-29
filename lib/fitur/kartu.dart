import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import 'draf.dart';
import 'pratinjau.dart';

class KartuUndangan extends StatefulWidget {
  const KartuUndangan({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<KartuUndangan> createState() => _KartuUndanganState();
}

class _KartuUndanganState extends State<KartuUndangan> {
  late final draf = Draf(widget.prefs, 'kartu');
  bool undangan = false;

  static const warna = [
    (Color(0xFF0D1B3E), PdfColor.fromInt(0xFF0D1B3E)),
    (Color(0xFF00695C), PdfColors.teal800),
    (Color(0xFF8E244D), PdfColor.fromInt(0xFF8E244D)),
    (Color(0xFF4E342E), PdfColors.brown800),
  ];
  int pilihan = 0;

  @override
  void dispose() {
    draf.dispose();
    super.dispose();
  }

  Future<Uint8List> susunKartu() async {
    const mm = PdfPageFormat.mm;
    final c = warna[pilihan].$2;
    String v(String k) => bersih(draf.teks(k));
    pw.Widget kartu() => pw.Container(
          width: 90 * mm,
          height: 55 * mm,
          color: c,
          padding: const pw.EdgeInsets.all(12),
          child: pw.Align(
            alignment: pw.Alignment.centerLeft,
            child: pw.FittedBox(
            fit: pw.BoxFit.scaleDown,
            child: pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(v('nama'),
                    style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.white)),
                for (final k in ['kerja', 'hp', 'email', 'alamat'])
                  if (v(k).isNotEmpty)
                    pw.Text(v(k),
                        style: const pw.TextStyle(
                            fontSize: 9, color: PdfColors.white)),
              ],
            ),
          ),
          ),
        );
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(8 * mm),
        build: (_) => pw.Center(
          child: pw.Wrap(
            spacing: 4 * mm,
            runSpacing: 2 * mm,
            children: [for (var i = 0; i < 8; i++) kartu()],
          ),
        ),
      ),
    );
    return doc.save();
  }

  Future<Uint8List> susunUndangan() async {
    final c = warna[pilihan].$2;
    String v(String k) => bersih(draf.teks(k));
    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(20),
        build: (_) => pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(20),
          decoration:
              pw.BoxDecoration(border: pw.Border.all(color: c, width: 4)),
          child: pw.Center(
            child: pw.FittedBox(
              fit: pw.BoxFit.scaleDown,
              child: pw.SizedBox(
                width: 320,
                child: pw.Column(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Text('UNDANGAN',
                        style: pw.TextStyle(
                            fontSize: 30,
                            fontWeight: pw.FontWeight.bold,
                            color: c)),
                    pw.SizedBox(height: 16),
                    pw.Text('Dengan hormat, kami mengundang Anda ke acara'),
                    pw.SizedBox(height: 12),
                    pw.Text(v('acara'),
                        textAlign: pw.TextAlign.center,
                        style: pw.TextStyle(fontSize: 20, color: c)),
                    pw.SizedBox(height: 16),
                    pw.Text('Waktu: ${v('waktu')}',
                        textAlign: pw.TextAlign.center),
                    pw.Text('Tempat: ${v('tempat')}',
                        textAlign: pw.TextAlign.center),
                    pw.SizedBox(height: 20),
                    pw.Text('Merupakan kehormatan bagi kami atas kehadiran '
                        'Bapak/Ibu/Saudara/i.',
                        textAlign: pw.TextAlign.center),
                    pw.SizedBox(height: 24),
                    pw.Text('Hormat kami,'),
                    pw.SizedBox(height: 24),
                    pw.Text(v('pengundang')),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return doc.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kartu & Undangan')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Kartu nama'),
                    selected: !undangan,
                    onSelected: (_) => setState(() => undangan = false),
                  ),
                  ChoiceChip(
                    label: const Text('Undangan'),
                    selected: undangan,
                    onSelected: (_) => setState(() => undangan = true),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                children: [
                  for (var i = 0; i < warna.length; i++)
                    InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => pilihan = i),
                      child: CircleAvatar(
                        backgroundColor: warna[i].$1,
                        child: pilihan == i
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white)
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (undangan) ...[
                draf.isian('acara', 'Nama acara'),
                draf.isian('waktu', 'Hari, tanggal, jam'),
                draf.isian('tempat', 'Tempat', baris: 2),
                draf.isian('pengundang', 'Nama pengundang'),
              ] else ...[
                draf.isian('nama', 'Nama'),
                draf.isian('kerja', 'Pekerjaan / usaha'),
                draf.isian('hp', 'No. HP'),
                draf.isian('email', 'Email / medsos'),
                draf.isian('alamat', 'Alamat'),
              ],
              FilledButton.icon(
                onPressed: () {
                  if (!undangan && bersih(draf.teks('nama')).isEmpty) {
                    pesanSingkat(context, 'Isi nama dulu');
                    return;
                  }
                  bukaPratinjau(
                    context,
                    undangan ? 'undangan.pdf' : 'kartu-nama.pdf',
                    undangan ? susunUndangan : susunKartu,
                  );
                },
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: const Text('Buat PDF'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
