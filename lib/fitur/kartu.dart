import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import 'desain.dart';
import 'draf.dart';
import 'pratinjau.dart';

/// (file, label, warna teks, warna aksen)
const _kartu = [
  ('k_navy', 'Navy emas', 0xFFFFFFFF, 0xFFD9B45F),
  ('k_putih', 'Segar', 0xFF17322A, 0xFF0F7A5C),
  ('k_gelap', 'Modern', 0xFFFFFFFF, 0xFFFF7A7F),
];

const _undangan = [
  ('u_bunga', 'Bunga', 0xFF4A3B35, 0xFFA66A4F),
  ('u_navy', 'Elegan', 0xFFF4E9CF, 0xFFD4AF61),
  ('u_pastel', 'Ceria', 0xFF35354A, 0xFFC2557A),
];

class KartuUndangan extends StatefulWidget {
  const KartuUndangan({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<KartuUndangan> createState() => _KartuUndanganState();
}

class _KartuUndanganState extends State<KartuUndangan> {
  late final draf = Draf(widget.prefs, 'kartu');
  late String? logo = widget.prefs.getString('kartuLogo');
  bool undangan = false;
  bool nikah = false;
  int gayaKartu = 0;
  int gayaUndangan = 0;

  @override
  void dispose() {
    draf.dispose();
    super.dispose();
  }

  Future<void> pilihLogo() async {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 400);
    if (file == null) return;
    final data = base64Encode(await file.readAsBytes());
    await widget.prefs.setString('kartuLogo', data);
    if (mounted) setState(() => logo = data);
  }

  String v(String k) => bersih(draf.teks(k));

  Future<Uint8List> susunKartu() async {
    const mm = PdfPageFormat.mm;
    final g = _kartu[gayaKartu];
    final latar = await muatLatar(g.$1);
    final huruf = await muatHuruf();
    final teks = PdfColor.fromInt(g.$3);
    final aksen = PdfColor.fromInt(g.$4);
    final data = logo ?? widget.prefs.getString('logoSaya');
    final gambar = data == null ? null : pw.MemoryImage(base64Decode(data));
    final tinggi = tinggiLogo(widget.prefs, const [30, 42, 54]);

    pw.Widget kartu() => pw.SizedBox(
          width: 90 * mm,
          height: 55 * mm,
          child: pw.Stack(
            fit: pw.StackFit.expand,
            children: [
              pw.Image(latar, fit: pw.BoxFit.fill),
              pw.Positioned(
                left: 18,
                top: 14,
                bottom: 14,
                child: pw.SizedBox(
                  width: 140,
                  child: pw.FittedBox(
                    fit: pw.BoxFit.scaleDown,
                    child: pw.SizedBox(
                      width: 140,
                      child: pw.Column(
                    mainAxisSize: pw.MainAxisSize.min,
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    mainAxisAlignment: pw.MainAxisAlignment.center,
                    children: [
                      if (gambar != null) ...[
                        pw.Image(gambar, height: tinggi),
                        pw.SizedBox(height: 6),
                      ],
                      pw.Text(v('nama'),
                          maxLines: 2,
                          style: pw.TextStyle(
                              font: huruf.tegas, fontSize: 13, color: teks)),
                      pw.Text(v('kerja'),
                          maxLines: 2,
                          style: pw.TextStyle(
                              font: huruf.tebal, fontSize: 8, color: aksen)),
                      pw.SizedBox(height: 5),
                      pw.Container(width: 28, height: 1.5, color: aksen),
                      pw.SizedBox(height: 5),
                      for (final k in ['hp', 'email', 'alamat'])
                        if (v(k).isNotEmpty)
                          pw.Text(v(k),
                              maxLines: 2,
                              style: pw.TextStyle(
                                  font: huruf.biasa,
                                  fontSize: 7,
                                  color: teks)),
                    ],
                  ),
                    ),
                  ),
                ),
              ),
            ],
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
            runSpacing: 4 * mm,
            children: [for (var i = 0; i < 8; i++) kartu()],
          ),
        ),
      ),
    );
    return doc.save();
  }

  Future<Uint8List> susunUndangan() async {
    final g = _undangan[gayaUndangan];
    final latar = await muatLatar(g.$1);
    final huruf = await muatHuruf();
    final teks = PdfColor.fromInt(g.$3);
    final aksen = PdfColor.fromInt(g.$4);
    pw.Widget t(String isi, pw.Font f, double ukuran, [PdfColor? warna]) =>
        pw.Text(isi,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
                font: f,
                fontSize: ukuran,
                color: warna ?? teks,
                lineSpacing: 3));
    pw.Widget jeda(double h) => pw.SizedBox(height: h);

    final doc = pw.Document();
    doc.addPage(
      pw.Page(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a5,
          margin: const pw.EdgeInsets.symmetric(horizontal: 52, vertical: 92),
          buildBackground: (_) => latarPenuh(latar),
        ),
        build: (_) => pw.Center(
          child: pw.FittedBox(
            fit: pw.BoxFit.scaleDown,
            child: pw.SizedBox(
              width: 310,
              child: pw.Column(
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  t(nikah ? 'UNDANGAN PERNIKAHAN' : 'UNDANGAN', huruf.tegas,
                      nikah ? 15 : 28, aksen),
                  jeda(12),
                  t(
                    nikah
                        ? 'Dengan memohon rahmat Tuhan Yang Maha Esa, kami '
                            'mengundang Bapak/Ibu/Saudara/i pada pernikahan'
                        : 'Dengan hormat, kami mengundang '
                            'Bapak/Ibu/Saudara/i untuk hadir pada acara',
                    huruf.biasa,
                    10,
                  ),
                  jeda(14),
                  if (nikah) ...[
                    t(v('pria'), huruf.indah, 36, aksen),
                    t('&', huruf.indah, 24),
                    t(v('wanita'), huruf.indah, 36, aksen),
                  ] else
                    t(v('acara'), huruf.indah, 34, aksen),
                  jeda(16),
                  pw.Container(width: 60, height: 1.2, color: aksen),
                  jeda(16),
                  t(v('waktu'), huruf.tebal, 11),
                  jeda(6),
                  t(v('tempat'), huruf.biasa, 10),
                  jeda(18),
                  t(
                    'Merupakan kehormatan dan kebahagiaan bagi kami atas '
                    'kehadiran Anda.',
                    huruf.biasa,
                    10,
                  ),
                  jeda(18),
                  t('Hormat kami,', huruf.biasa, 10),
                  jeda(4),
                  t(v('pengundang'), huruf.tebal, 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return doc.save();
  }

  Widget pilihan(String a, String b, bool kedua, ValueChanged<bool> ubah) {
    return Wrap(
      spacing: 8,
      children: [
        ChoiceChip(
          label: Text(a),
          selected: !kedua,
          onSelected: (_) => ubah(false),
        ),
        ChoiceChip(
          label: Text(b),
          selected: kedua,
          onSelected: (_) => ubah(true),
        ),
      ],
    );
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
              pilihan('Kartu nama', 'Undangan', undangan,
                  (x) => setState(() => undangan = x)),
              const SizedBox(height: 12),
              if (undangan) ...[
                PilihTemplate(
                  daftar: [for (final g in _undangan) (g.$1, g.$2)],
                  dipilih: gayaUndangan,
                  ubah: (i) => setState(() => gayaUndangan = i),
                  tinggi: 120,
                ),
                const SizedBox(height: 12),
                pilihan('Acara umum', 'Pernikahan', nikah,
                    (x) => setState(() => nikah = x)),
                const SizedBox(height: 12),
                if (nikah) ...[
                  draf.isian('pria', 'Nama mempelai pria'),
                  draf.isian('wanita', 'Nama mempelai wanita'),
                ] else
                  draf.isian('acara', 'Nama acara'),
                draf.isian('waktu', 'Hari, tanggal, jam'),
                draf.isian('tempat', 'Tempat', baris: 2),
                draf.isian('pengundang', 'Nama pengundang / keluarga'),
              ] else ...[
                PilihTemplate(
                  daftar: [for (final g in _kartu) (g.$1, g.$2)],
                  dipilih: gayaKartu,
                  ubah: (i) => setState(() => gayaKartu = i),
                ),
                const SizedBox(height: 12),
                draf.isian('nama', 'Nama'),
                draf.isian('kerja', 'Pekerjaan / usaha'),
                draf.isian('hp', 'No. HP'),
                draf.isian('email', 'Email / medsos'),
                draf.isian('alamat', 'Alamat'),
                OutlinedButton.icon(
                  onPressed: pilihLogo,
                  icon: const Icon(Icons.image_rounded),
                  label: Text(logo == null ? 'Pilih logo' : 'Ganti logo'),
                ),
                const SizedBox(height: 12),
                PilihUkuranLogo(prefs: widget.prefs),
              ],
              FilledButton.icon(
                onPressed: () {
                  if (!undangan && v('nama').isEmpty) {
                    pesanSingkat(context, 'Isi nama dulu');
                    return;
                  }
                  draf.selesai();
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
