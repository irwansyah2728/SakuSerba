import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'tanda_tangan.dart';

/// gaya: 0 = bingkai tebal, 1 = bingkai ganda, 2 = pita, 3 = sudut
class _Template {
  const _Template(this.nama, this.warna, this.pdf, this.latar, this.gaya,
      [this.teks = PdfColors.black]);
  final String nama;
  final Color warna;
  final PdfColor pdf;
  final PdfColor latar;
  final int gaya;
  final PdfColor teks;
}

const _template = [
  _Template('Emas', Color(0xFFFF8F00), PdfColors.amber800, PdfColors.white, 1),
  _Template('Biru', Color(0xFF1565C0), PdfColors.blue800, PdfColors.blue50, 0),
  _Template('Hijau', Color(0xFF2E7D32), PdfColors.green800, PdfColors.white, 0),
  _Template('Merah', Color(0xFFC62828), PdfColors.red800, PdfColors.red50, 1),
  _Template('Ungu', Color(0xFF6A1B9A), PdfColors.purple800, PdfColors.white, 2),
  _Template('Toska', Color(0xFF00695C), PdfColors.teal800, PdfColors.teal50, 3),
  _Template('Klasik', Color(0xFF4E342E), PdfColors.brown800,
      PdfColors.orange50, 3),
  _Template('Malam', Color(0xFF0D1B3E), PdfColors.amber400,
      PdfColor.fromInt(0xFF0D1B3E), 1, PdfColors.white),
];

/// Hiasan dan bingkai halaman sesuai gaya template.
pw.Widget _hias(_Template t, pw.Widget isi) {
  if (t.gaya == 2) {
    return pw.Column(
      children: [
        pw.Container(height: 36, color: t.pdf),
        pw.Expanded(
          child: pw.Padding(padding: const pw.EdgeInsets.all(24), child: isi),
        ),
        pw.Container(height: 36, color: t.pdf),
      ],
    );
  }
  if (t.gaya == 3) {
    pw.Widget siku(bool atas, bool kiri) {
      final garis = pw.BorderSide(color: t.pdf, width: 10);
      return pw.Positioned(
        top: atas ? 8 : null,
        bottom: atas ? null : 8,
        left: kiri ? 8 : null,
        right: kiri ? null : 8,
        child: pw.Container(
          width: 90,
          height: 90,
          decoration: pw.BoxDecoration(
            border: pw.Border(
              top: atas ? garis : pw.BorderSide.none,
              bottom: atas ? pw.BorderSide.none : garis,
              left: kiri ? garis : pw.BorderSide.none,
              right: kiri ? pw.BorderSide.none : garis,
            ),
          ),
        ),
      );
    }

    return pw.Stack(
      fit: pw.StackFit.expand,
      children: [
        pw.Padding(padding: const pw.EdgeInsets.all(40), child: isi),
        siku(true, true),
        siku(true, false),
        siku(false, true),
        siku(false, false),
      ],
    );
  }
  final dalam = pw.Container(
    padding: const pw.EdgeInsets.all(24),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: t.pdf, width: t.gaya == 1 ? 2 : 8),
    ),
    child: isi,
  );
  if (t.gaya == 0) return dalam;
  return pw.Container(
    padding: const pw.EdgeInsets.all(6),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: t.pdf, width: 6),
    ),
    child: dalam,
  );
}

class Sertifikat extends StatefulWidget {
  const Sertifikat({super.key, this.namaAwal = '', this.acaraAwal = ''});
  final String namaAwal;
  final String acaraAwal;

  @override
  State<Sertifikat> createState() => _SertifikatState();
}

class _SertifikatState extends State<Sertifikat> {
  final judul = TextEditingController(text: 'SERTIFIKAT');
  late final acara = TextEditingController(text: widget.acaraAwal);
  late final nama = TextEditingController(text: widget.namaAwal);
  final penanda = TextEditingController();
  final nomor = TextEditingController();
  final tanggal = TextEditingController();
  int pilihan = 0;
  Uint8List? logo;
  Uint8List? tanda;

  @override
  void dispose() {
    judul.dispose();
    acara.dispose();
    nama.dispose();
    penanda.dispose();
    nomor.dispose();
    tanggal.dispose();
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
          if (nomor.text.isNotEmpty)
            pw.Text('Nomor: ${nomor.text}',
                style: pw.TextStyle(fontSize: 12, color: t.teks)),
          pw.SizedBox(height: 16),
          pw.Text('Diberikan kepada',
              style: pw.TextStyle(fontSize: 16, color: t.teks)),
          pw.SizedBox(height: 12),
          pw.Text(n, style: pw.TextStyle(fontSize: 34, color: t.teks)),
          pw.SizedBox(height: 16),
          pw.Text(acara.text,
              textAlign: pw.TextAlign.center,
              style: pw.TextStyle(fontSize: 16, color: t.teks)),
          pw.SizedBox(height: 16),
          if (tanggal.text.isNotEmpty)
            pw.Text(tanggal.text,
                style: pw.TextStyle(fontSize: 13, color: t.teks)),
          if (gambarTanda != null) pw.Image(gambarTanda, height: 60),
          if (penanda.text.isNotEmpty)
            pw.Text(penanda.text,
                style: pw.TextStyle(fontSize: 14, color: t.teks)),
        ],
      );
      doc.addPage(
        pw.Page(
          pageTheme: pw.PageTheme(
            pageFormat: PdfPageFormat.a4.landscape,
            margin: pw.EdgeInsets.zero,
          ),
          build: (_) => pw.Container(
            color: t.latar,
            padding: const pw.EdgeInsets.all(28),
            child: _hias(
              t,
              pw.Center(
                child: pw.FittedBox(
                  fit: pw.BoxFit.scaleDown,
                  child: pw.SizedBox(width: 680, child: isi),
                ),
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
            isian(nomor, 'Nomor sertifikat (boleh kosong)', Icons.tag_rounded),
            isian(acara, 'Keterangan / acara', Icons.event_rounded),
            isian(tanggal, 'Tempat & tanggal (boleh kosong)',
                Icons.calendar_month_rounded),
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
