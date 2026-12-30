import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import 'draf.dart';
import 'nota.dart' show terbilang;
import 'pratinjau.dart';
import 'simpan.dart';
import 'word.dart';

/// (kunci, label, jumlah baris)
typedef Kolom = (String, String, int);

const _proposal = <Kolom>[
  ('judul', 'Nama kegiatan', 1),
  ('penyelenggara', 'Organisasi / panitia', 1),
  ('kota', 'Kota', 1),
  ('latar', 'Latar belakang', 4),
  ('tujuan', 'Tujuan kegiatan', 3),
  ('waktu', 'Waktu dan tempat', 2),
  ('peserta', 'Peserta', 2),
  ('anggaran', 'Anggaran, per baris: barang; jumlah; harga', 4),
  ('penutup', 'Penutup', 3),
  ('ketua', 'Nama ketua panitia', 1),
  ('sekretaris', 'Nama sekretaris', 1),
];

const _pkl = <Kolom>[
  ('judul', 'Nama instansi tempat PKL / magang', 1),
  ('nama', 'Nama siswa / mahasiswa', 1),
  ('nim', 'NIS / NIM', 1),
  ('kelas', 'Kelas / jurusan', 1),
  ('kampus', 'Sekolah / kampus', 1),
  ('kota', 'Kota', 1),
  ('periode', 'Periode PKL', 1),
  ('pembimbing', 'Pembimbing sekolah', 1),
  ('lapangan', 'Pembimbing lapangan', 1),
  ('pengantar', 'Kata pengantar', 4),
  ('latar', 'Latar belakang', 4),
  ('tujuan', 'Tujuan PKL', 3),
  ('profil', 'Profil instansi', 4),
  ('kegiatan', 'Uraian kegiatan', 6),
  ('hasil', 'Hasil yang diperoleh', 4),
  ('simpul', 'Kesimpulan', 3),
  ('saran', 'Saran', 3),
];

const _notulen = <Kolom>[
  ('judul', 'Agenda rapat', 1),
  ('waktu', 'Hari, tanggal, jam', 1),
  ('tempat', 'Tempat', 1),
  ('pimpinan', 'Pimpinan rapat', 1),
  ('notulis', 'Notulis', 1),
  ('peserta', 'Peserta yang hadir', 3),
  ('bahas', 'Pembahasan', 6),
  ('putusan', 'Keputusan', 4),
];

const _kwitansi = <Kolom>[
  ('nomor', 'Nomor kwitansi (boleh kosong)', 1),
  ('dari', 'Sudah terima dari', 1),
  ('jumlah', 'Jumlah uang (Rp)', 1),
  ('untuk', 'Untuk pembayaran', 2),
  ('kota', 'Kota', 1),
  ('penerima', 'Nama penerima', 1),
];

enum JenisDokumen {
  proposal('Proposal Kegiatan', _proposal),
  pkl('Laporan PKL', _pkl),
  notulen('Notulen Rapat', _notulen),
  kwitansi('Kwitansi', _kwitansi);

  const JenisDokumen(this.judul, this.kolom);
  final String judul;
  final List<Kolom> kolom;
}

/// Satu bab: judul dan isi (sub judul, teks).
typedef _Bab = (String, List<(String, String)>);

class BuatDokumen extends StatefulWidget {
  const BuatDokumen({super.key, required this.prefs, required this.jenis});
  final SharedPreferences prefs;
  final JenisDokumen jenis;

  @override
  State<BuatDokumen> createState() => _BuatDokumenState();
}

class _BuatDokumenState extends State<BuatDokumen> {
  late final draf = Draf(widget.prefs, 'dok_${widget.jenis.name}');

  @override
  void dispose() {
    draf.dispose();
    super.dispose();
  }

  String v(String k) => bersih(draf.teks(k));

  pw.MemoryImage? gambar(String kunci) {
    final d = widget.prefs.getString(kunci);
    return d == null ? null : pw.MemoryImage(base64Decode(d));
  }

  List<_Bab> get bab => switch (widget.jenis) {
        JenisDokumen.proposal => [
            ('LATAR BELAKANG', [('', v('latar'))]),
            ('TUJUAN', [('', v('tujuan'))]),
            (
              'PELAKSANAAN',
              [('Waktu dan tempat', v('waktu')), ('Peserta', v('peserta'))]
            ),
            ('ANGGARAN BIAYA', const []),
            ('PENUTUP', [('', v('penutup'))]),
          ],
        JenisDokumen.pkl => [
            ('KATA PENGANTAR', [('', v('pengantar'))]),
            (
              'BAB I PENDAHULUAN',
              [('1.1 Latar Belakang', v('latar')), ('1.2 Tujuan', v('tujuan'))]
            ),
            ('BAB II PROFIL INSTANSI', [('', v('profil'))]),
            (
              'BAB III PELAKSANAAN',
              [
                ('3.1 Uraian Kegiatan', v('kegiatan')),
                ('3.2 Hasil', v('hasil'))
              ]
            ),
            (
              'BAB IV PENUTUP',
              [('4.1 Kesimpulan', v('simpul')), ('4.2 Saran', v('saran'))]
            ),
          ],
        _ => const [],
      };

  List<List<String>> get anggaran {
    final baris = <List<String>>[];
    var total = 0;
    for (final l in v('anggaran').split('\n')) {
      final p = l.split(';');
      if (p.first.trim().isEmpty) continue;
      final jumlah = p.length > 1 ? angka(p[1]) : 1;
      final harga = p.length > 2 ? angka(p[2]) : 0;
      total += jumlah * harga;
      baris.add(
          [p.first.trim(), '$jumlah', rupiah(harga), rupiah(jumlah * harga)]);
    }
    return [
      ...baris,
      ['TOTAL', '', '', rupiah(total)],
    ];
  }

  pw.Widget tandaTangan(String jabatan, String nama) => pw.Column(
        children: [
          pw.Text(jabatan),
          pw.SizedBox(height: 56),
          pw.Text(nama.isEmpty ? '(........................)' : nama),
        ],
      );

  /// Dua kali susun: yang pertama mencatat halaman untuk daftar isi.
  Future<Uint8List> susun() async {
    final halaman = <String, int>{};
    buatPanjang(halaman);
    return buatPanjang(halaman).save();
  }

  pw.Document buatPanjang(Map<String, int> halaman) {
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(
          base: pw.Font.times(), bold: pw.Font.timesBold()),
    );
    const cm = PdfPageFormat.cm;
    final format = PdfPageFormat.a4.copyWith(
      marginLeft: 4 * cm,
      marginTop: 3 * cm,
      marginRight: 3 * cm,
      marginBottom: 3 * cm,
    );
    final tebal = pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold);
    const biasa = pw.TextStyle(fontSize: 12, lineSpacing: 6);
    final pkl = widget.jenis == JenisDokumen.pkl;
    final logo = gambar('logoSaya');

    pw.Widget tengah(String t) => pw.Center(
        child: pw.Text(t, textAlign: pw.TextAlign.center, style: tebal));
    void lembar(List<pw.Widget> Function() anak) => doc.addPage(
          pw.MultiPage(
            pageFormat: format,
            maxPages: 100,
            footer: (c) => pw.Center(child: pw.Text('${c.pageNumber}')),
            build: (_) => anak(),
          ),
        );

    doc.addPage(
      pw.Page(
        pageFormat: format,
        build: (_) => pw.SizedBox(
          width: double.infinity,
          child: pw.Column(
            children: [
              tengah(pkl
                  ? 'LAPORAN PRAKTIK KERJA LAPANGAN'
                  : 'PROPOSAL KEGIATAN'),
              pw.SizedBox(height: 10),
              tengah(v('judul').toUpperCase()),
              if (pkl) pw.Text(v('periode')),
              pw.Spacer(),
              if (logo != null) pw.Image(logo, height: 150),
              pw.Spacer(),
              if (pkl) ...[
                pw.Text('Disusun oleh:'),
                pw.Text(v('nama')),
                pw.Text(v('nim')),
                pw.Text(v('kelas')),
              ],
              pw.Spacer(),
              tengah((pkl ? v('kampus') : v('penyelenggara')).toUpperCase()),
              tengah('${v('kota')} ${DateTime.now().year}'),
            ],
          ),
        ),
      ),
    );

    if (pkl) {
      lembar(() => [
            tengah('LEMBAR PENGESAHAN'),
            pw.SizedBox(height: 24),
            pw.Text(
              'Laporan PKL di ${v('judul')} oleh ${v('nama')} '
              '(${v('nim')}) telah diperiksa dan disetujui.',
              style: biasa,
            ),
            pw.SizedBox(height: 40),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                tandaTangan('Pembimbing Sekolah', v('pembimbing')),
                tandaTangan('Pembimbing Lapangan', v('lapangan')),
              ],
            ),
          ]);
    }

    lembar(() => [
          tengah('DAFTAR ISI'),
          pw.SizedBox(height: 20),
          for (final b in bab)
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 8),
              child: pw.Row(
                children: [
                  pw.Expanded(child: pw.Text(b.$1, style: biasa)),
                  pw.Text('${halaman[b.$1] ?? ''}', style: biasa),
                ],
              ),
            ),
        ]);

    for (final b in bab) {
      lembar(() => [
            pw.Builder(builder: (c) {
              halaman[b.$1] = c.pageNumber;
              return pw.SizedBox();
            }),
            tengah(b.$1),
            pw.SizedBox(height: 18),
            for (final s in b.$2) ...[
              if (s.$1.isNotEmpty)
                pw.Padding(
                  padding: const pw.EdgeInsets.only(top: 8, bottom: 8),
                  child: pw.Text(s.$1,
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
                ),
              for (final p in s.$2.split('\n'))
                if (p.trim().isNotEmpty)
                  pw.Paragraph(text: p.trim(), style: biasa),
            ],
            if (b.$1 == 'ANGGARAN BIAYA')
              pw.TableHelper.fromTextArray(
                headers: ['Barang', 'Jumlah', 'Harga', 'Total'],
                data: anggaran,
              ),
            if (b.$1 == 'PENUTUP') ...[
              pw.SizedBox(height: 30),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  tandaTangan('Ketua Panitia', v('ketua')),
                  tandaTangan('Sekretaris', v('sekretaris')),
                ],
              ),
            ],
          ]);
    }
    return doc;
  }

  Future<Uint8List> susunNotulen() async {
    final doc = pw.Document();
    pw.Widget sub(String t) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 12, bottom: 4),
          child:
              pw.Text(t, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        );
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(56),
        build: (_) => [
          pw.Center(
            child: pw.Text('NOTULEN RAPAT',
                style: pw.TextStyle(
                    fontSize: 16, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 16),
          pw.Text('Agenda: ${v('judul')}'),
          pw.Text('Waktu: ${v('waktu')}'),
          pw.Text('Tempat: ${v('tempat')}'),
          pw.Text('Pimpinan: ${v('pimpinan')}'),
          sub('Peserta'),
          for (final p in v('peserta').split('\n')) pw.Text(p),
          sub('Pembahasan'),
          for (final p in v('bahas').split('\n')) pw.Paragraph(text: p),
          sub('Keputusan'),
          for (final p in v('putusan').split('\n')) pw.Paragraph(text: p),
          pw.SizedBox(height: 30),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              tandaTangan('Pimpinan Rapat', v('pimpinan')),
              tandaTangan('Notulis', v('notulis')),
            ],
          ),
        ],
      ),
    );
    return doc.save();
  }

  Future<Uint8List> susunKwitansi() async {
    final doc = pw.Document();
    final logo = gambar('logoSaya');
    final ttd = gambar('ttdSaya');
    final jumlah = angka(draf.teks('jumlah'));
    pw.Widget baris(String a, String b) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 10),
          child: pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.SizedBox(width: 130, child: pw.Text(a)),
              pw.Text(': '),
              pw.Expanded(child: pw.Text(b)),
            ],
          ),
        );
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5.landscape,
        margin: const pw.EdgeInsets.all(24),
        build: (_) => pw.Container(
          padding: const pw.EdgeInsets.all(20),
          decoration: pw.BoxDecoration(border: pw.Border.all(width: 2)),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                children: [
                  if (logo != null) ...[
                    pw.Image(logo, height: 40),
                    pw.SizedBox(width: 12),
                  ],
                  pw.Text('KWITANSI',
                      style: pw.TextStyle(
                          fontSize: 22, fontWeight: pw.FontWeight.bold)),
                  pw.Spacer(),
                  if (v('nomor').isNotEmpty) pw.Text('No. ${v('nomor')}'),
                ],
              ),
              pw.SizedBox(height: 18),
              baris('Sudah terima dari', v('dari')),
              baris('Uang sejumlah', '${terbilang(jumlah)} rupiah'),
              baris('Untuk pembayaran', v('untuk')),
              pw.Spacer(),
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.end,
                children: [
                  pw.Container(
                    padding: const pw.EdgeInsets.all(10),
                    color: PdfColors.grey300,
                    child: pw.Text(rupiah(jumlah),
                        style: pw.TextStyle(
                            fontSize: 16, fontWeight: pw.FontWeight.bold)),
                  ),
                  pw.Spacer(),
                  pw.Column(
                    children: [
                      pw.Text('${v('kota')} ${tanggalPanjang(DateTime.now())}'),
                      pw.SizedBox(
                        height: 46,
                        child: ttd == null ? null : pw.Image(ttd),
                      ),
                      pw.Text(v('penerima')),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    return doc.save();
  }

  Future<void> word() async {
    draf.selesai();
    final isi = StringBuffer(judulWord(widget.jenis.judul.toUpperCase()));
    if (widget.jenis == JenisDokumen.notulen ||
        widget.jenis == JenisDokumen.kwitansi) {
      for (final k in widget.jenis.kolom) {
        isi.write(subWord(k.$2));
        isi.write(teksWord(draf.teks(k.$1)));
      }
    } else {
      isi.write(judulWord(draf.teks('judul').toUpperCase()));
      for (final b in bab) {
        isi.write(halamanBaruWord);
        isi.write(judulWord(b.$1));
        for (final s in b.$2) {
          if (s.$1.isNotEmpty) isi.write(subWord(s.$1));
          isi.write(teksWord(s.$2));
        }
        if (b.$1 == 'ANGGARAN BIAYA') {
          isi.write(teksWord(anggaran.map((r) => r.join('  |  ')).join('\n')));
        }
      }
    }
    await eksporWord(widget.jenis.name, isi.toString());
  }

  bool siap() {
    final utama = widget.jenis == JenisDokumen.kwitansi ? 'jumlah' : 'judul';
    if (draf.teks(utama).isNotEmpty) return true;
    pesanSingkat(context,
        'Isi ${utama == 'jumlah' ? 'jumlah uang' : 'kolom pertama'} dulu');
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.jenis.judul)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              draf.tombol(() => setState(() {})),
              for (final k in widget.jenis.kolom)
                draf.isian(k.$1, k.$2, baris: k.$3),
              FilledButton.icon(
                onPressed: () {
                  if (!siap()) return;
                  draf.selesai();
                  bukaPratinjau(
                    context,
                    '${widget.jenis.name}.pdf',
                    switch (widget.jenis) {
                      JenisDokumen.notulen => susunNotulen,
                      JenisDokumen.kwitansi => susunKwitansi,
                      _ => susun,
                    },
                  );
                },
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: const Text('Buat PDF'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  if (siap()) word();
                },
                icon: const Icon(Icons.description_rounded),
                label: const Text('Ekspor ke Word'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
