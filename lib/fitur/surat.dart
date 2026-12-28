import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'pratinjau.dart';
import 'tanda_tangan.dart';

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
  const Surat({super.key});

  @override
  State<Surat> createState() => _SuratState();
}

class _SuratState extends State<Surat> {
  int pilihan = 0;
  final kota = TextEditingController();
  final isian = [for (var i = 0; i < 6; i++) TextEditingController()];
  Uint8List? tanda;

  @override
  void dispose() {
    kota.dispose();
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

  Future<Uint8List> susun() async {
    final j = _jenis[pilihan];
    final nilai = [
      for (var i = 0; i < j.isian.length; i++)
        isian[i].text.trim().isEmpty ? '..........' : isian[i].text.trim(),
    ];
    final gambar = tanda == null ? null : pw.MemoryImage(tanda!);
    final tempat = kota.text.trim().isEmpty ? '' : '${kota.text.trim()}, ';
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(56),
        build: (_) => [
          pw.Center(
            child: pw.Text(j.judul,
                style: pw.TextStyle(
                    fontSize: 16, fontWeight: pw.FontWeight.bold)),
          ),
          pw.SizedBox(height: 24),
          for (final p in j.susun(nilai)) ...[
            pw.Text(p,
                style: const pw.TextStyle(fontSize: 12, lineSpacing: 4)),
            pw.SizedBox(height: 14),
          ],
          pw.SizedBox(height: 20),
          pw.Align(
            alignment: pw.Alignment.centerRight,
            child: pw.Column(
              children: [
                pw.Text('$tempat${tanggalPanjang(DateTime.now())}'),
                pw.Text('Hormat saya,'),
                if (gambar != null)
                  pw.Image(gambar, height: 60)
                else
                  pw.SizedBox(height: 60),
                pw.Text(nilai[0]),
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
      appBar: AppBar(title: const Text('Surat Otomatis')),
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
          ],
        ),
      ),
    );
  }
}
