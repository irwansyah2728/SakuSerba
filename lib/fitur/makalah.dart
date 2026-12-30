import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import '../layanan_ai.dart';
import 'desain.dart';
import 'draf.dart';
import 'pratinjau.dart';
import 'word.dart';

class Makalah extends StatefulWidget {
  const Makalah({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Makalah> createState() => _MakalahState();
}

class _MakalahState extends State<Makalah> {
  late int slot = widget.prefs.getInt('makalahSlot') ?? 0;
  late final draf = Draf(widget.prefs, kunciSlot(slot));

  String kunciSlot(int i) => i == 0 ? 'makalah' : 'makalah_$i';

  void pindah(int i) {
    setState(() {
      draf.ganti(kunciSlot(i));
      slot = i;
    });
    widget.prefs.setInt('makalahSlot', i);
  }
  late String? logo = widget.prefs.getString('makalahLogo');
  String? sedang;
  int sampul = 0;

  static const desain = [('m_biru', 'Biru'), ('m_emas', 'Bingkai emas')];

  /// kunci, judul bagian, perintah untuk AI
  static const bagian = [
    ('latar', 'Latar belakang', 'latar belakang sekitar 3 paragraf'),
    ('rumusan', 'Rumusan masalah', '3 rumusan masalah bernomor'),
    ('tujuan', 'Tujuan penulisan', '3 tujuan penulisan bernomor'),
    ('bahas', 'Pembahasan', 'pembahasan yang runtut, maksimal 700 kata'),
    ('simpul', 'Kesimpulan', 'kesimpulan sekitar 2 paragraf'),
    ('saran', 'Saran', 'saran sekitar 1 paragraf'),
  ];

  @override
  void dispose() {
    draf.dispose();
    super.dispose();
  }

  Future<void> pilihLogo() async {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 500);
    if (file == null) return;
    final data = base64Encode(await file.readAsBytes());
    await widget.prefs.setString('makalahLogo', data);
    if (mounted) setState(() => logo = data);
  }

  Future<void> bantu(String kunci, String perintah) async {
    final judul = draf.teks('judul');
    if (judul.isEmpty) {
      pesanSingkat(context, 'Isi judul makalah dulu');
      return;
    }
    if (draf.teks(kunci).isNotEmpty) {
      final ganti = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Ganti isi bagian ini?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Ganti'),
            ),
          ],
        ),
      );
      if (ganti != true || !mounted) return;
    }
    setState(() => sedang = kunci);
    try {
      final jawab = await tanyaAi(
        widget.prefs,
        'Tulis $perintah untuk makalah berjudul "$judul". Pakai bahasa '
        'Indonesia baku. Jangan tulis judul bagian, jangan pakai markdown, '
        'dan jangan mengarang kutipan atau sumber.',
      );
      if (!mounted) return;
      draf[kunci].text = jawab;
      draf.diubah();
    } catch (e) {
      if (mounted) pesanSingkat(context, '$e');
    } finally {
      if (mounted) setState(() => sedang = null);
    }
  }

  /// Dua kali susun: yang pertama mencatat halaman untuk daftar isi.
  Future<Uint8List> susun() async {
    final halaman = <String, int>{};
    await buatDokumen(halaman);
    return (await buatDokumen(halaman)).save();
  }

  Future<void> word() async {
    draf.selesai();
    String v(String k) => draf.teks(k);
    await eksporWord('makalah', [
      judulWord('MAKALAH'),
      judulWord(v('judul').toUpperCase()),
      judulWord('Disusun oleh: ${v('nama')}'),
      judulWord('${v('kampus')} ${v('tahun')}'),
      halamanBaruWord,
      judulWord('BAB I PENDAHULUAN'),
      subWord('1.1 Latar Belakang'),
      teksWord(v('latar')),
      subWord('1.2 Rumusan Masalah'),
      teksWord(v('rumusan')),
      subWord('1.3 Tujuan Penulisan'),
      teksWord(v('tujuan')),
      halamanBaruWord,
      judulWord('BAB II PEMBAHASAN'),
      teksWord(v('bahas')),
      halamanBaruWord,
      judulWord('BAB III PENUTUP'),
      subWord('3.1 Kesimpulan'),
      teksWord(v('simpul')),
      subWord('3.2 Saran'),
      teksWord(v('saran')),
      halamanBaruWord,
      judulWord('DAFTAR PUSTAKA'),
      teksWord(v('pustaka')),
    ].join());
  }

  Future<pw.Document> buatDokumen(Map<String, int> nomor) async {
    const cm = PdfPageFormat.cm;
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(
        base: pw.Font.times(),
        bold: pw.Font.timesBold(),
      ),
    );
    final format = PdfPageFormat.a4.copyWith(
      marginLeft: 4 * cm,
      marginTop: 4 * cm,
      marginRight: 3 * cm,
      marginBottom: 3 * cm,
    );
    String v(String k) => bersih(draf.teks(k));
    final tebal = pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold);
    const biasa = pw.TextStyle(fontSize: 12, lineSpacing: 6);
    final data = logo ?? widget.prefs.getString('logoSaya');
    final gambar = data == null ? null : pw.MemoryImage(base64Decode(data));
    final tinggi = tinggiLogo(widget.prefs, const [120, 150, 180]);

    pw.Widget judulBab(String a, String b) => pw.Padding(
          padding: const pw.EdgeInsets.only(bottom: 20),
          child: pw.Center(
            child: pw.Text(b.isEmpty ? a : '$a\n$b',
                textAlign: pw.TextAlign.center, style: tebal),
          ),
        );

    List<pw.Widget> isi(String teks) => [
          for (final p in teks.split('\n'))
            if (p.trim().isNotEmpty) ...[
              pw.Text(p.trim(),
                  style: biasa,
                  textAlign: pw.TextAlign.justify,
                  overflow: pw.TextOverflow.span),
              pw.SizedBox(height: 8),
            ],
        ];

    pw.Widget sub(String t) => pw.Padding(
          padding: const pw.EdgeInsets.only(top: 8, bottom: 8),
          child: pw.Text(t,
              style: pw.TextStyle(
                  fontSize: 12, fontWeight: pw.FontWeight.bold)),
        );

    void bab(List<pw.Widget> Function() anak, [String? tanda]) {
      doc.addPage(
        pw.MultiPage(
          pageFormat: format,
          maxPages: 100,
          footer: (c) => pw.Center(child: pw.Text('${c.pageNumber}')),
          build: (_) => [
            if (tanda != null)
              pw.Builder(builder: (c) {
                nomor[tanda] = c.pageNumber;
                return pw.SizedBox();
              }),
            ...anak(),
          ],
        ),
      );
    }

    final latar =
        sampul == 0 ? null : await muatLatar(desain[sampul - 1].$1);
    doc.addPage(
      pw.Page(
        pageTheme: pw.PageTheme(
          pageFormat: format,
          buildBackground: latar == null ? null : (_) => latarPenuh(latar),
        ),
        build: (_) => pw.SizedBox(
          width: double.infinity,
          child: pw.Column(
            children: [
              pw.Text('MAKALAH', style: tebal),
              pw.SizedBox(height: 8),
              pw.Text(v('judul').toUpperCase(),
                  textAlign: pw.TextAlign.center, style: tebal),
              pw.SizedBox(height: 12),
              if (v('dosen').isNotEmpty) pw.Text('Dosen/Guru: ${v('dosen')}'),
              pw.Spacer(),
              if (gambar != null) pw.Image(gambar, height: tinggi),
              pw.Spacer(),
              pw.Text('Disusun oleh:'),
              pw.Text(v('nama'), textAlign: pw.TextAlign.center),
              if (v('nim').isNotEmpty) pw.Text('NIM/NIS: ${v('nim')}'),
              if (v('kelas').isNotEmpty) pw.Text(v('kelas')),
              pw.Spacer(),
              pw.Text(v('kampus').toUpperCase(),
                  textAlign: pw.TextAlign.center, style: tebal),
              pw.Text('${v('kota')} ${v('tahun')}'.trim(), style: tebal),
            ],
          ),
        ),
      ),
    );

    bab(() => [
          judulBab('KATA PENGANTAR', ''),
          ...isi('Puji syukur ke hadirat Tuhan Yang Maha Esa atas rahmat-Nya '
              'sehingga makalah berjudul "${v('judul')}" dapat diselesaikan.\n'
              'Penulis menyadari makalah ini masih memiliki kekurangan. Oleh '
              'karena itu, kritik dan saran yang membangun sangat diharapkan.\n'
              'Semoga makalah ini bermanfaat bagi pembaca.'),
          pw.SizedBox(height: 20),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Text('Penulis'),
          ),
        ], 'Kata Pengantar');

    bab(() => [
          judulBab('DAFTAR ISI', ''),
          for (final d in const [
            'Kata Pengantar',
            'BAB I Pendahuluan',
            '      1.1 Latar Belakang',
            '      1.2 Rumusan Masalah',
            '      1.3 Tujuan Penulisan',
            'BAB II Pembahasan',
            'BAB III Penutup',
            '      3.1 Kesimpulan',
            '      3.2 Saran',
            'Daftar Pustaka',
          ])
            pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 8),
              child: pw.Row(
                children: [
                  pw.Expanded(child: pw.Text(d, style: biasa)),
                  pw.Text('${nomor[d] ?? ''}', style: biasa),
                ],
              ),
            ),
        ]);

    bab(() => [
          judulBab('BAB I', 'PENDAHULUAN'),
          sub('1.1 Latar Belakang'),
          ...isi(v('latar')),
          sub('1.2 Rumusan Masalah'),
          ...isi(v('rumusan')),
          sub('1.3 Tujuan Penulisan'),
          ...isi(v('tujuan')),
        ], 'BAB I Pendahuluan');
    bab(() => [judulBab('BAB II', 'PEMBAHASAN'), ...isi(v('bahas'))],
        'BAB II Pembahasan');
    bab(() => [
          judulBab('BAB III', 'PENUTUP'),
          sub('3.1 Kesimpulan'),
          ...isi(v('simpul')),
          sub('3.2 Saran'),
          ...isi(v('saran')),
        ], 'BAB III Penutup');
    bab(() => [judulBab('DAFTAR PUSTAKA', ''), ...isi(v('pustaka'))],
        'Daftar Pustaka');
    return doc;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pembuat Makalah')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Wrap(
                spacing: 8,
                children: [
                  for (var i = 0; i < 3; i++)
                    ChoiceChip(
                      label: Text('Draf ${i + 1}'),
                      selected: slot == i,
                      onSelected:
                          sedang != null ? null : (_) => pindah(i),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              draf.tombol(() => setState(() {})),
              const Text('Desain sampul'),
              const SizedBox(height: 8),
              ChoiceChip(
                label: const Text('Resmi polos'),
                selected: sampul == 0,
                onSelected: (_) => setState(() => sampul = 0),
              ),
              const SizedBox(height: 8),
              PilihTemplate(
                daftar: desain,
                dipilih: sampul - 1,
                ubah: (i) => setState(() => sampul = i + 1),
                tinggi: 110,
              ),
              const SizedBox(height: 12),
              draf.isian('judul', 'Judul makalah'),
              draf.isian('nama', 'Nama penyusun (boleh beberapa)', baris: 2),
              draf.isian('nim', 'NIM / NIS'),
              draf.isian('kelas', 'Kelas / program studi'),
              draf.isian('dosen', 'Nama dosen / guru'),
              draf.isian('kampus', 'Sekolah / kampus'),
              draf.isian('kota', 'Kota'),
              draf.isian('tahun', 'Tahun'),
              OutlinedButton.icon(
                onPressed: pilihLogo,
                icon: const Icon(Icons.image_rounded),
                label: Text(logo == null ? 'Pilih logo' : 'Ganti logo'),
              ),
              PilihUkuranLogo(prefs: widget.prefs),
              const SizedBox(height: 16),
              const Text(
                'Draf AI bisa salah. Baca, perbaiki, dan isi daftar pustaka '
                'dari sumber yang benar-benar kamu pakai.',
              ),
              for (final b in bagian) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed:
                        sedang != null ? null : () => bantu(b.$1, b.$3),
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: Text(sedang == b.$1
                        ? 'Menulis...'
                        : 'Bantu AI: ${b.$2}'),
                  ),
                ),
                draf.isian(b.$1, b.$2, baris: 4),
              ],
              draf.isian('pustaka', 'Daftar pustaka (satu per baris)',
                  baris: 4),
              FilledButton.icon(
                onPressed: () {
                  if (draf.teks('judul').isEmpty) {
                    pesanSingkat(context, 'Isi judul makalah dulu');
                    return;
                  }
                  draf.selesai();
                  bukaPratinjau(context, 'makalah.pdf', susun);
                },
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: const Text('Buat PDF'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: word,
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
