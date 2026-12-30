import 'dart:convert';
import 'dart:typed_data';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import '../efek.dart';
import 'desain.dart';
import 'draf.dart';
import 'pratinjau.dart';
import 'tanda_tangan.dart';

class _Gaya {
  const _Gaya(this.file, this.nama, this.utama, this.aksen);
  final String file;
  final String nama;
  final int utama;
  final int aksen;
}

const _gaya = [
  _Gaya('s_gelombang', 'Gelombang', 0xFF2B357E, 0xFFD6293B),
  _Gaya('s_emas', 'Emas', 0xFF5A4316, 0xFFA8781C),
  _Gaya('s_navy', 'Navy', 0xFF0E1F45, 0xFFA8802A),
  _Gaya('s_geometris', 'Geometris', 0xFF12483A, 0xFF0F8A64),
  _Gaya('s_marun', 'Marun', 0xFF4A1620, 0xFF9B2335),
  _Gaya('s_ungu', 'Ungu', 0xFF33205F, 0xFF7A3FC0),
];

class Sertifikat extends StatefulWidget {
  const Sertifikat({
    super.key,
    required this.prefs,
    this.namaAwal = '',
    this.acaraAwal = '',
  });
  final SharedPreferences prefs;
  final String namaAwal;
  final String acaraAwal;

  @override
  State<Sertifikat> createState() => _SertifikatState();
}

class _SertifikatState extends State<Sertifikat> {
  late final Draf draf;
  late List<String> logo;
  int pilihan = 0;
  bool namaIndah = false;
  Uint8List? tanda;

  static const contoh = {
    'judul': 'SERTIFIKAT',
    'sub': 'PENGHARGAAN',
    'ket': 'Telah menyelesaikan pelatihan "Nama Pelatihan" yang '
        'diselenggarakan oleh Nama Lembaga pada tanggal 1 Januari 2027',
    'jabatan': 'Ketua Panitia',
  };

  @override
  void initState() {
    super.initState();
    draf = Draf(widget.prefs, 'sertifikat');
    for (final e in contoh.entries) {
      if (draf[e.key].text.isEmpty) draf[e.key].text = e.value;
    }
    if (widget.namaAwal.isNotEmpty) draf['nama'].text = widget.namaAwal;
    if (widget.acaraAwal.isNotEmpty) {
      draf['ket'].text = 'Telah mengikuti kegiatan "${widget.acaraAwal}"';
    }
    logo = widget.prefs.getStringList('sertLogo') ?? [];
    pilihan =
        (widget.prefs.getInt('sertGaya') ?? 0).clamp(0, _gaya.length - 1);
  }

  @override
  void dispose() {
    draf.dispose();
    super.dispose();
  }

  Future<void> tambahLogo() async {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 600);
    if (file == null) return;
    final data = base64Encode(await file.readAsBytes());
    if (!mounted) return;
    setState(() => logo = [...logo, data]);
    widget.prefs.setStringList('sertLogo', logo);
  }

  /// File .txt (satu nama per baris) atau .csv (kolom pertama).
  Future<void> imporNama() async {
    try {
      final file = await openFile();
      if (file == null) return;
      final csv = file.name.toLowerCase().endsWith('.csv');
      final nama = [
        for (var b in (await file.readAsString()).split('\n'))
          if ((b = (csv ? b.split(RegExp('[;,\t]')).first : b)
                  .replaceAll('"', '')
                  .trim())
              .isNotEmpty)
            b,
      ];
      if (!mounted || nama.isEmpty) return;
      setState(() => draf['nama'].text = nama.join('\n'));
      draf.diubah();
      pesanSingkat(context, '${nama.length} nama diambil');
    } catch (_) {
      if (mounted) pesanSingkat(context, 'File tidak bisa dibaca');
    }
  }

  Future<void> buatTanda() async {
    final data = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute(builder: (_) => const TandaTangan()),
    );
    if (data != null && mounted) setState(() => tanda = data);
  }

  List<String> get daftarNama => draf['nama']
      .text
      .split('\n')
      .map((n) => n.trim())
      .where((n) => n.isNotEmpty)
      .toList();

  Future<Uint8List> susun() async {
    final g = _gaya[pilihan];
    final latar = await muatLatar(g.file);
    final huruf = await muatHuruf();
    final utama = PdfColor.fromInt(g.utama);
    final aksen = PdfColor.fromInt(g.aksen);
    final logoSaya = widget.prefs.getString('logoSaya');
    final gambarLogo = [
      for (final l in logo.isNotEmpty ? logo : [if (logoSaya != null) logoSaya])
        pw.MemoryImage(base64Decode(l)),
    ];
    final ttdSaya = widget.prefs.getString('ttdSaya');
    final ttd = tanda ?? (ttdSaya == null ? null : base64Decode(ttdSaya));
    final gambarTanda = ttd == null ? null : pw.MemoryImage(ttd);
    final tinggi = tinggiLogo(widget.prefs, const [48, 64, 82]);

    /// Satu baris, mengecil sendiri kalau kepanjangan.
    pw.Widget sebaris(String teks, pw.TextStyle s, double h) => pw.SizedBox(
          width: 600,
          height: h,
          child: pw.FittedBox(
            fit: pw.BoxFit.scaleDown,
            child: pw.Text(teks, style: s),
          ),
        );
    String v(String k) => bersih(draf.teks(k));

    pw.TextStyle gaya(pw.Font f, double ukuran,
            [PdfColor? warna, double jarak = 0]) =>
        pw.TextStyle(
          font: f,
          fontSize: ukuran,
          color: warna ?? utama,
          letterSpacing: jarak,
          lineSpacing: 6,
        );

    /// Teks di antara tanda kutip diberi warna aksen.
    pw.Widget keterangan(String teks) {
      final potong = teks.split('"');
      return pw.RichText(
        textAlign: pw.TextAlign.center,
        text: pw.TextSpan(
          children: [
            for (var i = 0; i < potong.length; i++)
              pw.TextSpan(
                text: i.isOdd ? '"${potong[i]}"' : potong[i],
                style: gaya(huruf.biasa, 13, i.isOdd ? aksen : utama),
              ),
          ],
        ),
      );
    }

    pw.Widget kotak(pw.Widget isi) => pw.Container(
          padding:
              const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: const pw.BoxDecoration(
            color: PdfColors.white,
            borderRadius: pw.BorderRadius.all(pw.Radius.circular(20)),
          ),
          child: isi,
        );

    final doc = pw.Document();
    for (final n in daftarNama) {
      doc.addPage(
        pw.Page(
          pageTheme: pw.PageTheme(
            pageFormat: PdfPageFormat.a4.landscape,
            margin: pw.EdgeInsets.zero,
            buildBackground: (_) => latarPenuh(latar),
          ),
          build: (_) => pw.Stack(
            fit: pw.StackFit.expand,
            children: [
              if (gambarLogo.isNotEmpty)
                pw.Positioned(
                  top: 16,
                  left: 30,
                  right: 30,
                  child: pw.Row(
                    mainAxisAlignment: gambarLogo.length == 1
                        ? pw.MainAxisAlignment.center
                        : pw.MainAxisAlignment.spaceBetween,
                    children: [
                      for (final l in gambarLogo)
                        kotak(pw.Image(l, height: tinggi)),
                    ],
                  ),
                ),
              pw.Positioned(
                top: gambarLogo.isEmpty ? 84 : tinggi + 36,
                left: 110,
                right: 110,
                bottom: 172,
                child: pw.Center(
                  child: pw.FittedBox(
                    fit: pw.BoxFit.scaleDown,
                    child: pw.SizedBox(
                      width: 600,
                      child: pw.Column(
                        mainAxisSize: pw.MainAxisSize.min,
                        children: [
                          if (v('nomor').isNotEmpty)
                            pw.Text(v('nomor'),
                                style: gaya(huruf.biasa, 11)),
                          pw.SizedBox(height: 4),
                          sebaris(v('judul'),
                              gaya(huruf.tegas, 38, utama, 6), 50),
                          sebaris(v('sub'),
                              gaya(huruf.biasa, 13, utama, 8), 20),
                          pw.SizedBox(height: 10),
                          pw.Text('Diberikan Kepada:',
                              style: gaya(huruf.tebal, 12)),
                          pw.SizedBox(height: 8),
                          pw.Container(
                            padding:
                                const pw.EdgeInsets.fromLTRB(16, 0, 16, 4),
                            decoration: pw.BoxDecoration(
                              border: pw.Border(
                                bottom:
                                    pw.BorderSide(color: aksen, width: 1.5),
                              ),
                            ),
                            child: pw.Text(
                              bersih(n),
                              textAlign: pw.TextAlign.center,
                              style: namaIndah
                                  ? gaya(huruf.indah, 44)
                                  : gaya(huruf.tegas, 30, utama, 2),
                            ),
                          ),
                          pw.SizedBox(height: 14),
                          keterangan(v('ket')),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              pw.Positioned(
                left: 0,
                right: 0,
                bottom: 56,
                child: pw.Column(
                  children: [
                    if (v('tanggal').isNotEmpty)
                      pw.Text(v('tanggal'), style: gaya(huruf.biasa, 10)),
                    pw.SizedBox(
                      height: 56,
                      child: gambarTanda == null
                          ? null
                          : pw.Image(gambarTanda),
                    ),
                    pw.Container(width: 210, height: 1, color: utama),
                    pw.SizedBox(height: 5),
                    pw.Text(v('penanda').toUpperCase(),
                        style: gaya(huruf.tegas, 11)),
                    pw.Text(v('jabatan'), style: gaya(huruf.biasa, 9)),
                  ],
                ),
              ),
              if (v('tautan').isNotEmpty)
                pw.Positioned(
                  left: 100,
                  bottom: 50,
                  child: pw.Container(
                    color: PdfColors.white,
                    padding: const pw.EdgeInsets.all(6),
                    child: pw.Column(
                      children: [
                        pw.BarcodeWidget(
                          barcode: pw.Barcode.qrCode(),
                          data: draf.teks('tautan'),
                          width: 56,
                          height: 56,
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text('VERIFIKASI', style: gaya(huruf.tebal, 7)),
                      ],
                    ),
                  ),
                ),
              if (v('dukung').isNotEmpty)
                pw.Positioned(
                  right: 80,
                  bottom: 50,
                  child: kotak(
                    pw.Column(
                      children: [
                        pw.Text('Didukung oleh',
                            style: gaya(huruf.biasa, 8)),
                        pw.Text(v('dukung'),
                            style: gaya(huruf.tegas, 12)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
    }
    return doc.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buat Sertifikat')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Pilih template'),
              const SizedBox(height: 8),
              PilihTemplate(
                daftar: [for (final g in _gaya) (g.file, g.nama)],
                dipilih: pilihan,
                ubah: (i) {
                  setState(() => pilihan = i);
                  widget.prefs.setInt('sertGaya', i);
                },
              ),
              const SizedBox(height: 16),
              draf.tombol(() => setState(() {
                    for (final e in contoh.entries) {
                      if (draf[e.key].text.isEmpty) draf[e.key].text = e.value;
                    }
                  })),
              draf.isian('nomor', 'Nomor sertifikat (boleh kosong)'),
              draf.isian('judul', 'Judul'),
              draf.isian('sub', 'Sub judul'),
              draf.isian('nama', 'Nama penerima (satu baris satu nama)',
                  baris: 3),
              TextButton.icon(
                onPressed: imporNama,
                icon: const Icon(Icons.upload_file_rounded),
                label: const Text('Ambil nama dari file (.txt / .csv)'),
              ),
              draf.isian('ket', 'Keterangan (teks dalam "kutip" berwarna)',
                  baris: 3),
              draf.isian('tanggal', 'Tempat & tanggal (boleh kosong)'),
              draf.isian('penanda', 'Nama penanda tangan'),
              draf.isian('jabatan', 'Jabatan'),
              draf.isian('tautan', 'Link verifikasi untuk QR (boleh kosong)'),
              draf.isian('dukung', 'Didukung oleh (boleh kosong)'),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Nama pakai huruf sambung'),
                value: namaIndah,
                onChanged: (v) => setState(() => namaIndah = v),
              ),
              Text('Logo di bagian atas (${logo.length}/3)'),
              Wrap(
                spacing: 8,
                children: [
                  for (var i = 0; i < logo.length; i++)
                    InputChip(
                      label: Text('Logo ${i + 1}'),
                      onDeleted: () {
                        setState(() => logo = [...logo]..removeAt(i));
                        widget.prefs.setStringList('sertLogo', logo);
                      },
                    ),
                  if (logo.length < 3)
                    ActionChip(
                      avatar: const Icon(Icons.add_rounded),
                      label: const Text('Tambah logo'),
                      onPressed: tambahLogo,
                    ),
                ],
              ),
              const SizedBox(height: 8),
              PilihUkuranLogo(prefs: widget.prefs),
              OutlinedButton.icon(
                onPressed: buatTanda,
                icon: const Icon(Icons.draw_rounded),
                label: Text(
                    tanda == null ? 'Tanda tangan' : 'Ganti tanda tangan'),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () {
                  if (daftarNama.isEmpty) {
                    pesanSingkat(context, 'Isi minimal satu nama');
                    return;
                  }
                  draf.selesai();
                  bukaPratinjau(context, 'sertifikat.pdf', susun);
                  rayakan(context);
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
