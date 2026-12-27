import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'tanda_tangan.dart';

class _Template {
  const _Template(this.nama, this.warna, this.pdf, this.latar, this.ganda);
  final String nama;
  final Color warna;
  final PdfColor pdf;
  final PdfColor latar;
  final bool ganda;
}

const _template = [
  _Template('Emas', Color(0xFFFF8F00), PdfColors.amber800, PdfColors.white, true),
  _Template('Biru', Color(0xFF1565C0), PdfColors.blue800, PdfColors.blue50, false),
  _Template('Hijau', Color(0xFF2E7D32), PdfColors.green800, PdfColors.white, false),
  _Template('Merah', Color(0xFFC62828), PdfColors.red800, PdfColors.red50, true),
];

class Sertifikat extends StatefulWidget {
  const Sertifikat({super.key});

  @override
  State<Sertifikat> createState() => _SertifikatState();
}

class _SertifikatState extends State<Sertifikat> {
  final judul = TextEditingController(text: 'SERTIFIKAT');
  final acara = TextEditingController();
  final nama = TextEditingController();
  final penanda = TextEditingController();
  int pilihan = 0;
  Uint8List? logo;
  Uint8List? tanda;

  @override
  void dispose() {
    judul.dispose();
    acara.dispose();
    nama.dispose();
    penanda.dispose();
    super.dispose();
  }

  Future<void> pilihLogo() async {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 600);
    if (file == null) return;
    final data = await file.readAsBytes();
    if (mounted) setState(() => logo = data);
  }

  Future<void> buatTanda() async {
    final data = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute(builder: (_) => const TandaTangan()),
    );
    if (data != null && mounted) setState(() => tanda = data);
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
    final t = _template[pilihan];
    final gambarLogo = logo == null ? null : pw.MemoryImage(logo!);
    final gambarTanda = tanda == null ? null : pw.MemoryImage(tanda!);
    final doc = pw.Document();
    for (final n in daftar) {
      final isi = pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          if (gambarLogo != null) ...[
            pw.Image(gambarLogo, height: 70),
            pw.SizedBox(height: 10),
          ],
          pw.Text(judul.text,
              style: pw.TextStyle(
                  fontSize: 44,
                  fontWeight: pw.FontWeight.bold,
                  color: t.pdf)),
          pw.SizedBox(height: 16),
          pw.Text('Diberikan kepada', style: const pw.TextStyle(fontSize: 16)),
          pw.SizedBox(height: 12),
          pw.Text(n, style: const pw.TextStyle(fontSize: 34)),
          pw.SizedBox(height: 16),
          pw.Text(acara.text,
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(fontSize: 16)),
          pw.SizedBox(height: 16),
          if (gambarTanda != null) pw.Image(gambarTanda, height: 60),
          if (penanda.text.isNotEmpty)
            pw.Text(penanda.text, style: const pw.TextStyle(fontSize: 14)),
        ],
      );
      final bingkai = pw.Container(
        padding: const pw.EdgeInsets.all(24),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: t.pdf, width: t.ganda ? 2 : 8),
        ),
        child: pw.Center(
          child: pw.FittedBox(
            fit: pw.BoxFit.scaleDown,
            child: pw.SizedBox(width: 680, child: isi),
          ),
        ),
      );
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape,
          build: (_) => pw.Container(
            color: t.latar,
            padding: const pw.EdgeInsets.all(8),
            child: t.ganda
                ? pw.Container(
                    padding: const pw.EdgeInsets.all(6),
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(color: t.pdf, width: 6),
                    ),
                    child: bingkai,
                  )
                : bingkai,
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

  Widget lampiran(String label, Uint8List? data, IconData ikon,
      VoidCallback pilih, VoidCallback hapus) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Card(
        child: ListTile(
          leading: data == null
              ? Icon(ikon)
              : Container(
                  color: Colors.white,
                  width: 56,
                  height: 40,
                  child: Image.memory(data),
                ),
          title: Text(label),
          trailing: data == null
              ? const Icon(Icons.add_circle_outline_rounded)
              : IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: hapus,
                ),
          onTap: pilih,
        ),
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
            const Text('Pilih template'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (var i = 0; i < _template.length; i++)
                  ChoiceChip(
                    avatar: CircleAvatar(backgroundColor: _template[i].warna),
                    showCheckmark: false,
                    label: Text(_template[i].nama),
                    selected: pilihan == i,
                    onSelected: (_) => setState(() => pilihan = i),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            isian(judul, 'Judul', Icons.title_rounded),
            isian(acara, 'Keterangan / acara', Icons.event_rounded),
            isian(nama, 'Nama penerima (satu baris satu nama)',
                Icons.group_rounded,
                baris: 4),
            lampiran('Logo instansi', logo, Icons.image_rounded, pilihLogo,
                () => setState(() => logo = null)),
            lampiran('Tanda tangan', tanda, Icons.draw_rounded, buatTanda,
                () => setState(() => tanda = null)),
            isian(penanda, 'Nama penanda tangan', Icons.badge_rounded),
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
