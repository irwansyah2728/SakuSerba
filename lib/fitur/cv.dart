import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import 'draf.dart';
import 'pratinjau.dart';

class BuatCv extends StatefulWidget {
  const BuatCv({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<BuatCv> createState() => _BuatCvState();
}

class _BuatCvState extends State<BuatCv> {
  late final draf = Draf(widget.prefs, 'cv');
  late String? foto = widget.prefs.getString('cvFoto');

  @override
  void dispose() {
    draf.dispose();
    super.dispose();
  }

  Future<void> pilihFoto() async {
    final file = await ImagePicker().pickImage(
        source: ImageSource.gallery, maxWidth: 500, imageQuality: 85);
    if (file == null) return;
    final data = base64Encode(await file.readAsBytes());
    await widget.prefs.setString('cvFoto', data);
    if (mounted) setState(() => foto = data);
  }

  Future<Uint8List> susun() async {
    String v(String k) => bersih(draf.teks(k));
    const biru = PdfColors.blue900;
    final gambar = foto == null ? null : pw.MemoryImage(base64Decode(foto!));
    List<pw.Widget> blok(String judul, String isi) => [
          if (isi.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(judul,
                style: pw.TextStyle(
                    fontSize: 13,
                    fontWeight: pw.FontWeight.bold,
                    color: biru)),
            pw.Divider(color: biru, thickness: 1),
            for (final b in isi.split('\n'))
              if (b.trim().isNotEmpty)
                pw.Text(b.trim(),
                    style: const pw.TextStyle(fontSize: 11, lineSpacing: 3),
                    overflow: pw.TextOverflow.span),
          ],
        ];
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (_) => [
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(v('nama'),
                        style: pw.TextStyle(
                            fontSize: 26,
                            fontWeight: pw.FontWeight.bold,
                            color: biru)),
                    pw.SizedBox(height: 6),
                    for (final k in ['ttl', 'alamat', 'hp', 'email'])
                      if (v(k).isNotEmpty) pw.Text(v(k)),
                  ],
                ),
              ),
              if (gambar != null)
                pw.Image(gambar,
                    width: 85, height: 113, fit: pw.BoxFit.cover),
            ],
          ),
          ...blok('PROFIL', v('profil')),
          ...blok('PENDIDIKAN', v('didik')),
          ...blok('PENGALAMAN', v('kerja')),
          ...blok('KEAHLIAN', v('ahli')),
        ],
      ),
    );
    return doc.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembuat CV')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              draf.isian('nama', 'Nama lengkap'),
              draf.isian('ttl', 'Tempat, tanggal lahir'),
              draf.isian('alamat', 'Alamat'),
              draf.isian('hp', 'No. HP'),
              draf.isian('email', 'Email'),
              OutlinedButton.icon(
                onPressed: pilihFoto,
                icon: const Icon(Icons.portrait_rounded),
                label: Text(foto == null ? 'Pilih foto' : 'Ganti foto'),
              ),
              const SizedBox(height: 12),
              draf.isian('profil', 'Profil singkat', baris: 3),
              draf.isian('didik', 'Pendidikan (satu per baris)', baris: 3),
              draf.isian('kerja', 'Pengalaman (satu per baris)', baris: 3),
              draf.isian('ahli', 'Keahlian (satu per baris)', baris: 3),
              FilledButton.icon(
                onPressed: () {
                  if (draf.teks('nama').isEmpty) {
                    pesanSingkat(context, 'Isi nama dulu');
                    return;
                  }
                  bukaPratinjau(context, 'cv.pdf', susun);
                },
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: const Text('Buat CV'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
