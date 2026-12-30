import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import 'desain.dart';
import 'draf.dart';
import 'pratinjau.dart';
import 'simpan.dart';
import 'tanda_tangan.dart';
import 'word.dart';

class _Jenis {
  const _Jenis(this.nama, this.isian, this.judul, this.susun);
  final String nama;
  final List<String> isian;
  final String judul;

  /// Menyusun paragraf dari isian (urutannya sama dengan [isian]).
  final List<String> Function(List<String>) susun;
}

final _jenis = [
  _Jenis(
    'Izin',
    ['Nama', 'Kelas / jabatan', 'Ditujukan kepada', 'Lama izin', 'Alasan'],
    'SURAT IZIN',
    (v) => [
      'Kepada Yth. ${v[2]}\ndi tempat',
      'Dengan hormat,',
      'Saya yang bertanda tangan di bawah ini:\nNama: ${v[0]}\n'
          'Kelas / jabatan: ${v[1]}',
      'Dengan ini memohon izin tidak dapat hadir selama ${v[3]} '
          'karena ${v[4]}.',
      'Demikian surat ini saya sampaikan. Atas perhatian dan izinnya, '
          'saya ucapkan terima kasih.',
    ],
  ),
  _Jenis(
    'Izin sakit',
    ['Nama siswa', 'Kelas', 'Ditujukan kepada', 'Lama izin', 'Nama orang tua'],
    'SURAT IZIN SAKIT',
    (v) => [
      'Kepada Yth. ${v[2]}\ndi tempat',
      'Dengan hormat,',
      'Saya, ${v[4]}, orang tua/wali dari:\nNama: ${v[0]}\nKelas: ${v[1]}',
      'Memberitahukan bahwa anak kami tidak dapat mengikuti pelajaran selama '
          '${v[3]} karena sakit.',
      'Atas perhatian dan izinnya, kami ucapkan terima kasih.',
    ],
  ),
  _Jenis(
    'Keterangan usaha',
    ['Nama pemilik', 'NIK', 'Alamat', 'Nama usaha', 'Jenis usaha', 'Sejak'],
    'SURAT PERNYATAAN MEMILIKI USAHA',
    (v) => [
      'Saya yang bertanda tangan di bawah ini:\nNama: ${v[0]}\n'
          'NIK: ${v[1]}\nAlamat: ${v[2]}',
      'Menyatakan bahwa saya memiliki usaha ${v[3]} di bidang ${v[4]} yang '
          'berjalan sejak ${v[5]}.',
      'Demikian pernyataan ini saya buat dengan sebenarnya.',
    ],
  ),
  _Jenis(
    'Peminjaman',
    ['Nama', 'Jabatan / kelas', 'Ditujukan kepada', 'Barang / tempat',
      'Waktu pakai', 'Keperluan'],
    'SURAT PEMINJAMAN',
    (v) => [
      'Kepada Yth. ${v[2]}\ndi tempat',
      'Dengan hormat,',
      'Saya yang bertanda tangan di bawah ini:\nNama: ${v[0]}\n'
          'Jabatan / kelas: ${v[1]}',
      'Bermaksud meminjam ${v[3]} pada ${v[4]} untuk keperluan ${v[5]}. Kami '
          'akan menjaga dan mengembalikannya dalam keadaan baik.',
      'Atas perhatian dan izinnya, saya ucapkan terima kasih.',
    ],
  ),
  _Jenis(
    'Pengunduran diri',
    ['Nama', 'Jabatan', 'Nama perusahaan', 'Tanggal berhenti'],
    'SURAT PENGUNDURAN DIRI',
    (v) => [
      'Kepada Yth. Pimpinan ${v[2]}\ndi tempat',
      'Dengan hormat,',
      'Saya yang bertanda tangan di bawah ini:\nNama: ${v[0]}\n'
          'Jabatan: ${v[1]}',
      'Dengan ini mengajukan pengunduran diri dari ${v[2]} terhitung mulai '
          '${v[3]}.',
      'Terima kasih atas kesempatan dan bimbingan selama saya bekerja. Mohon '
          'maaf apabila ada kekurangan.',
    ],
  ),
  _Jenis(
    'Undangan rapat',
    ['Ditujukan kepada', 'Hari / tanggal', 'Jam', 'Tempat', 'Agenda',
      'Pengundang'],
    'SURAT UNDANGAN RAPAT',
    (v) => [
      'Kepada Yth. ${v[0]}\ndi tempat',
      'Dengan hormat,',
      'Kami mengundang Bapak/Ibu/Saudara untuk hadir pada rapat:\n'
          'Hari / tanggal: ${v[1]}\nJam: ${v[2]}\nTempat: ${v[3]}\n'
          'Agenda: ${v[4]}',
      'Demikian undangan ini kami sampaikan. Atas kehadirannya kami ucapkan '
          'terima kasih.\n\nPengundang: ${v[5]}',
    ],
  ),
  _Jenis(
    'Lamaran',
    [
      'Nama',
      'Alamat',
      'No. HP',
      'Pendidikan terakhir',
      'Posisi dilamar',
      'Nama perusahaan',
    ],
    'SURAT LAMARAN KERJA',
    (v) => [
      'Kepada Yth. Pimpinan ${v[5]}\ndi tempat',
      'Dengan hormat,',
      'Saya yang bertanda tangan di bawah ini:\nNama: ${v[0]}\n'
          'Alamat: ${v[1]}\nNo. HP: ${v[2]}\nPendidikan terakhir: ${v[3]}',
      'Bermaksud melamar pekerjaan sebagai ${v[4]} di ${v[5]}. Saya siap '
          'bekerja dengan sungguh-sungguh dan mengikuti seleksi yang '
          'ditentukan.',
      'Demikian surat lamaran ini saya buat. Atas perhatian Bapak/Ibu, '
          'saya ucapkan terima kasih.',
    ],
  ),
  _Jenis(
    'Pernyataan',
    ['Nama', 'NIK', 'Alamat', 'Isi pernyataan'],
    'SURAT PERNYATAAN',
    (v) => [
      'Saya yang bertanda tangan di bawah ini:\nNama: ${v[0]}\n'
          'NIK: ${v[1]}\nAlamat: ${v[2]}',
      'Dengan ini menyatakan bahwa ${v[3]}.',
      'Demikian pernyataan ini saya buat dengan sebenarnya dan penuh '
          'tanggung jawab.',
    ],
  ),
  _Jenis(
    'Kuasa',
    [
      'Nama pemberi kuasa',
      'Alamat pemberi kuasa',
      'Nama penerima kuasa',
      'Alamat penerima kuasa',
      'Keperluan',
    ],
    'SURAT KUASA',
    (v) => [
      'Saya yang bertanda tangan di bawah ini:\nNama: ${v[0]}\n'
          'Alamat: ${v[1]}',
      'Memberikan kuasa kepada:\nNama: ${v[2]}\nAlamat: ${v[3]}',
      'Untuk ${v[4]}.',
      'Demikian surat kuasa ini dibuat untuk digunakan sebagaimana '
          'mestinya.\n\nPenerima kuasa,\n\n\n\n${v[2]}',
    ],
  ),
];

class Surat extends StatefulWidget {
  const Surat({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Surat> createState() => _SuratState();
}

class _SuratState extends State<Surat> {
  int pilihan = 0;
  final kota = TextEditingController();
  final isian = [for (var i = 0; i < 6; i++) TextEditingController()];
  Uint8List? tanda;
  late final kop = Draf(widget.prefs, 'kop');
  late String? logo = widget.prefs.getString('kopLogo');

  Future<void> pilihLogo() async {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 400);
    if (file == null) return;
    final data = base64Encode(await file.readAsBytes());
    await widget.prefs.setString('kopLogo', data);
    if (mounted) setState(() => logo = data);
  }

  @override
  void dispose() {
    kota.dispose();
    kop.dispose();
    for (final c in isian) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> buatTanda() async {
    final data = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute(builder: (_) => const TandaTangan()),
    );
    if (data != null && mounted) setState(() => tanda = data);
  }

  void simpanDraf() {
    final data = bacaData(widget.prefs, 'suratDraf');
    final j = _jenis[pilihan];
    data.insert(0, {
      'jenis': j.nama,
      'isian': [for (var i = 0; i < j.isian.length; i++) isian[i].text],
      'kota': kota.text,
    });
    tulisData(widget.prefs, 'suratDraf', data.take(20).toList());
    pesanSingkat(context, 'Draf surat disimpan');
  }

  void daftarDraf() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => StatefulBuilder(
        builder: (lembar, segar) {
          final data = bacaData(widget.prefs, 'suratDraf');
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                if (data.isEmpty) const Text('Belum ada draf'),
                for (var i = 0; i < data.length; i++)
                  ListTile(
                    title: Text('${data[i]['jenis']}'),
                    subtitle: Text((data[i]['isian'] as List)
                        .where((v) => '$v'.isNotEmpty)
                        .take(2)
                        .join(' - ')),
                    onTap: () {
                      final n =
                          _jenis.indexWhere((j) => j.nama == data[i]['jenis']);
                      if (n < 0) return;
                      final nilai = data[i]['isian'] as List;
                      setState(() {
                        pilihan = n;
                        for (var k = 0; k < isian.length; k++) {
                          isian[k].text = k < nilai.length ? '${nilai[k]}' : '';
                        }
                        kota.text = '${data[i]['kota']}';
                      });
                      Navigator.pop(lembar);
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () {
                        data.removeAt(i);
                        tulisData(widget.prefs, 'suratDraf', data);
                        segar(() {});
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> word() async {
    final j = _jenis[pilihan];
    final nilai = [
      for (var i = 0; i < j.isian.length; i++)
        isian[i].text.trim().isEmpty ? '..........' : isian[i].text.trim(),
    ];
    final tempat = kota.text.trim().isEmpty ? '' : '${kota.text.trim()}, ';
    await eksporWord('surat', [
      judulWord(kop.teks('nama').toUpperCase()),
      teksWord(kop.teks('alamat')),
      judulWord(j.judul),
      for (final p in j.susun(nilai)) teksWord(p),
      kananWord('$tempat${tanggalPanjang(DateTime.now())}\n'
          'Hormat saya,\n\n\n\n${nilai[0]}'),
    ].join());
  }

  Future<Uint8List> susun() async {
    final j = _jenis[pilihan];
    final nilai = [
      for (var i = 0; i < j.isian.length; i++)
        isian[i].text.trim().isEmpty ? '..........' : isian[i].text.trim(),
    ];
    final ttdSaya = widget.prefs.getString('ttdSaya');
    final ttd = tanda ?? (ttdSaya == null ? null : base64Decode(ttdSaya));
    final gambar = ttd == null ? null : pw.MemoryImage(ttd);
    final tempat = kota.text.trim().isEmpty ? '' : '${kota.text.trim()}, ';
    final doc = pw.Document(
      theme: pw.ThemeData.withFont(
        base: pw.Font.times(),
        bold: pw.Font.timesBold(),
      ),
    );
    final namaKop = bersih(kop.teks('nama'));
    final data = logo ?? widget.prefs.getString('logoSaya');
    final gambarKop =
        data == null ? null : pw.MemoryImage(base64Decode(data));
    final tinggi = tinggiLogo(widget.prefs, const [56, 72, 90]);
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(56),
        build: (_) => [
          if (namaKop.isNotEmpty) ...[
            pw.Row(
              children: [
                if (gambarKop != null)
                  pw.SizedBox(
                    width: tinggi,
                    height: tinggi,
                    child: pw.Image(gambarKop, fit: pw.BoxFit.contain),
                  ),
                pw.Expanded(
                  child: pw.Column(
                    children: [
                      pw.Text(namaKop.toUpperCase(),
                          textAlign: pw.TextAlign.center,
                          style: pw.TextStyle(
                              fontSize: 17, fontWeight: pw.FontWeight.bold)),
                      pw.Text(bersih(kop.teks('alamat')),
                          textAlign: pw.TextAlign.center,
                          style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ),
                if (gambarKop != null) pw.SizedBox(width: tinggi),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Container(height: 2.5, color: PdfColors.black),
            pw.SizedBox(height: 2),
            pw.Container(height: 0.7, color: PdfColors.black),
            pw.SizedBox(height: 22),
          ],
          pw.Center(
            child: pw.Text(j.judul,
                style: pw.TextStyle(
                    fontSize: 14,
                    fontWeight: pw.FontWeight.bold,
                    decoration: pw.TextDecoration.underline)),
          ),
          pw.SizedBox(height: 24),
          for (final p in j.susun(nilai)) ...[
            pw.Text(bersih(p),
                style: const pw.TextStyle(fontSize: 12, lineSpacing: 4)),
            pw.SizedBox(height: 14),
          ],
          pw.SizedBox(height: 20),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(
              children: [
                pw.Text(bersih('$tempat${tanggalPanjang(DateTime.now())}')),
                pw.Text('Hormat saya,'),
                if (gambar != null)
                  pw.Image(gambar, height: 60)
                else
                  pw.SizedBox(height: 60),
                pw.Text(bersih(nilai[0])),
              ],
            ),
          ),
        ],
      ),
    );
    return doc.save();
  }

  @override
  Widget build(BuildContext context) {
    final j = _jenis[pilihan];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Surat Otomatis'),
        actions: [
          IconButton(
            tooltip: 'Simpan draf',
            icon: const Icon(Icons.save_rounded),
            onPressed: simpanDraf,
          ),
          IconButton(
            tooltip: 'Draf tersimpan',
            icon: const Icon(Icons.folder_open_rounded),
            onPressed: daftarDraf,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Wrap(
              spacing: 8,
              children: [
                for (var i = 0; i < _jenis.length; i++)
                  ChoiceChip(
                    label: Text(_jenis[i].nama),
                    selected: pilihan == i,
                    onSelected: (_) => setState(() {
                      pilihan = i;
                      for (final c in isian) {
                        c.clear();
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              shape: const Border(),
              title: const Text('Kop surat (boleh kosong)'),
              children: [
                const SizedBox(height: 4),
                kop.isian('nama', 'Nama instansi / organisasi'),
                kop.isian('alamat', 'Alamat dan kontak', baris: 2),
                OutlinedButton.icon(
                  onPressed: pilihLogo,
                  icon: const Icon(Icons.image_rounded),
                  label: Text(logo == null ? 'Pilih logo' : 'Ganti logo'),
                ),
                const SizedBox(height: 12),
                PilihUkuranLogo(prefs: widget.prefs),
              ],
            ),
            for (var i = 0; i < j.isian.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: isian[i],
                  minLines: 1,
                  maxLines: 4,
                  decoration: InputDecoration(labelText: j.isian[i]),
                ),
              ),
            TextField(
              controller: kota,
              decoration: const InputDecoration(labelText: 'Kota'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: buatTanda,
              icon: const Icon(Icons.draw_rounded),
              label: Text(
                  tanda == null ? 'Tanda tangan' : 'Ganti tanda tangan'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () => bukaPratinjau(context, 'surat.pdf', susun),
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
    );
  }
}
