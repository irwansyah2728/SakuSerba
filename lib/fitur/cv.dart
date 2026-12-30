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

class BuatCv extends StatefulWidget {
  const BuatCv({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<BuatCv> createState() => _BuatCvState();
}

class _BuatCvState extends State<BuatCv> {
  late final draf = Draf(widget.prefs, 'cv');
  late String? foto = widget.prefs.getString('cvFoto');
  int desain = 0;
  int warna = 0;

  static const pilihanWarna = [0xFF1F3A5F, 0xFF0F6B55, 0xFF7B2334, 0xFF33333D];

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
    final huruf = await muatHuruf();
    final biru = PdfColor.fromInt(pilihanWarna[warna]);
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
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(base: huruf.biasa, bold: huruf.tegas),
    );
    if (desain > 0) {
      doc.addPage(_halamanDesain(biru, gambar, v, blok));
      return doc.save();
    }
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

  /// Desain 1 = kolom samping berwarna, 2 = kepala berwarna.
  pw.Page _halamanDesain(
    PdfColor warnaUtama,
    pw.ImageProvider? gambar,
    String Function(String) v,
    List<pw.Widget> Function(String, String) blok,
  ) {
    const putih = pw.TextStyle(color: PdfColors.white, fontSize: 10);
    pw.Widget bulat(double sisi) => pw.ClipOval(
          child: pw.SizedBox(
            width: sisi,
            height: sisi,
            child: pw.Image(gambar!, fit: pw.BoxFit.cover),
          ),
        );
    final kontak = [
      for (final k in ['ttl', 'alamat', 'hp', 'email'])
        if (v(k).isNotEmpty) v(k),
    ];
    final nama = pw.TextStyle(
        fontSize: 22,
        fontWeight: pw.FontWeight.bold,
        color: PdfColors.white);
    pw.Widget badan(List<pw.Widget> anak, double lebar) => pw.FittedBox(
          fit: pw.BoxFit.scaleDown,
          child: pw.SizedBox(
            width: lebar,
            child: pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: anak,
            ),
          ),
        );
    final isi = [
      ...blok('PROFIL', v('profil')),
      ...blok('PENDIDIKAN', v('didik')),
      ...blok('PENGALAMAN', v('kerja')),
    ];
    return pw.Page(
      pageFormat: PdfPageFormat.a4,
      margin: pw.EdgeInsets.zero,
      build: (_) => desain == 1
          ? pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Container(
                  width: 190,
                  color: warnaUtama,
                  padding: const pw.EdgeInsets.all(22),
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      if (gambar != null) ...[
                        pw.Center(child: bulat(120)),
                        pw.SizedBox(height: 18),
                      ],
                      pw.Text(v('nama'), style: nama),
                      pw.SizedBox(height: 18),
                      pw.Text('KONTAK',
                          style: putih.copyWith(
                              fontWeight: pw.FontWeight.bold)),
                      for (final k in kontak) ...[
                        pw.SizedBox(height: 6),
                        pw.Text(k, style: putih),
                      ],
                      if (v('ahli').isNotEmpty) ...[
                        pw.SizedBox(height: 18),
                        pw.Text('KEAHLIAN',
                            style: putih.copyWith(
                                fontWeight: pw.FontWeight.bold)),
                        pw.SizedBox(height: 6),
                        pw.Text(v('ahli'),
                            style: putih.copyWith(lineSpacing: 5)),
                      ],
                    ],
                  ),
                ),
                pw.Expanded(
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.all(30),
                    child: pw.Align(
                      alignment: pw.Alignment.topCenter,
                      child: badan(isi, 345),
                    ),
                  ),
                ),
              ],
            )
          : pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: [
                pw.Container(
                  color: warnaUtama,
                  padding: const pw.EdgeInsets.all(30),
                  child: pw.Row(
                    children: [
                      if (gambar != null) ...[
                        bulat(100),
                        pw.SizedBox(width: 20),
                      ],
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(v('nama'), style: nama),
                            pw.SizedBox(height: 8),
                            for (final k in kontak) pw.Text(k, style: putih),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                pw.Expanded(
                  child: pw.Padding(
                    padding: const pw.EdgeInsets.fromLTRB(36, 14, 36, 30),
                    child: pw.Align(
                      alignment: pw.Alignment.topCenter,
                      child: badan(
                          [...isi, ...blok('KEAHLIAN', v('ahli'))], 520),
                    ),
                  ),
                ),
              ],
            ),
    );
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
              const Text('Desain'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final (i, n)
                      in ['Polos', 'Kolom samping', 'Kepala warna'].indexed)
                    ChoiceChip(
                      label: Text(n),
                      selected: desain == i,
                      onSelected: (_) => setState(() => desain = i),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                children: [
                  for (var i = 0; i < pilihanWarna.length; i++)
                    InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => setState(() => warna = i),
                      child: CircleAvatar(
                        backgroundColor: Color(pilihanWarna[i]),
                        child: warna == i
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white)
                            : null,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              draf.tombol(() => setState(() {})),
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
                  draf.selesai();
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
