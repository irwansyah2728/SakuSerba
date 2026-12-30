import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import 'pratinjau.dart';
import 'sertifikat.dart';
import 'simpan.dart';

class Absensi extends StatefulWidget {
  const Absensi({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Absensi> createState() => _AbsensiState();
}

class _AbsensiState extends State<Absensi> {
  late final acara = TextEditingController(
      text: widget.prefs.getString('absenAcara') ?? '');
  late List<String> nama = widget.prefs.getStringList('absenNama') ?? [];
  late final Set<String> hadir =
      (widget.prefs.getStringList('absenHadir') ?? []).toSet();
  final input = TextEditingController();

  @override
  void dispose() {
    acara.dispose();
    input.dispose();
    super.dispose();
  }

  void simpan() {
    widget.prefs.setString('absenAcara', acara.text);
    widget.prefs.setStringList('absenNama', nama);
    widget.prefs.setStringList('absenHadir', hadir.toList());
  }

  void tambah() {
    final baru = input.text
        .split(RegExp(r'[\n,]'))
        .map((n) => n.trim())
        .where((n) => n.isNotEmpty && !nama.contains(n));
    setState(() => nama = [...nama, ...baru.toSet()]);
    input.clear();
    simpan();
  }

  Future<Uint8List> susun() async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (_) => [
          pw.Text('DAFTAR HADIR',
              style:
                  pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Text(bersih(acara.text)),
          pw.Text(tanggalPanjang(DateTime.now())),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: ['No', 'Nama', 'Keterangan'],
            data: [
              for (var i = 0; i < nama.length; i++)
                [
                  '${i + 1}',
                  bersih(nama[i]),
                  hadir.contains(nama[i]) ? 'Hadir' : 'Tidak hadir',
                ],
            ],
            columnWidths: const {
              0: pw.FlexColumnWidth(1),
              1: pw.FlexColumnWidth(6),
              2: pw.FlexColumnWidth(3),
            },
          ),
          pw.SizedBox(height: 10),
          pw.Text('Hadir: ${hadir.length} dari ${nama.length}'),
        ],
      ),
    );
    return doc.save();
  }

  /// Satu catatan per tanggal dan kegiatan, yang lama ditimpa.
  void simpanHariIni() {
    final t = hari(DateTime.now());
    final data = bacaData(widget.prefs, 'absenRekap')
      ..removeWhere((r) => r['t'] == t && r['a'] == acara.text);
    data.insert(0, {
      't': t,
      'a': acara.text,
      'n': nama,
      'h': hadir.toList(),
    });
    tulisData(widget.prefs, 'absenRekap', data);
    setState(() {});
    pesanSingkat(context, 'Absensi tanggal $t disimpan');
  }

  void daftarRekap() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => StatefulBuilder(
        builder: (lembar, segar) {
          final data = bacaData(widget.prefs, 'absenRekap');
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                if (data.isEmpty) const Text('Belum ada yang disimpan'),
                for (var i = 0; i < data.length; i++)
                  ListTile(
                    title: Text('${data[i]['t']}  ${data[i]['a']}'),
                    subtitle: Text(
                        'Hadir ${(data[i]['h'] as List).length} dari '
                        '${(data[i]['n'] as List).length}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () {
                        data.removeAt(i);
                        tulisData(widget.prefs, 'absenRekap', data);
                        segar(() {});
                        setState(() {});
                      },
                    ),
                  ),
                if (data.isNotEmpty)
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(lembar);
                      bukaPratinjau(context, 'rekap-absensi.pdf', susunRekap);
                    },
                    icon: const Icon(Icons.picture_as_pdf_rounded),
                    label: const Text('PDF rekap semua tanggal'),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<Uint8List> susunRekap() async {
    final data = bacaData(widget.prefs, 'absenRekap');
    final ikut = <String, int>{};
    final masuk = <String, int>{};
    for (final r in data) {
      final h = (r['h'] as List).cast<String>().toSet();
      for (final n in (r['n'] as List).cast<String>()) {
        ikut[n] = (ikut[n] ?? 0) + 1;
        masuk[n] = (masuk[n] ?? 0) + (h.contains(n) ? 1 : 0);
      }
    }
    final orang = ikut.keys.toList()..sort();
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (_) => [
          pw.Text('REKAP KEHADIRAN',
              style:
                  pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.Text('${data.length} pertemuan'),
          pw.SizedBox(height: 12),
          pw.TableHelper.fromTextArray(
            headers: ['No', 'Nama', 'Hadir', 'Dari', 'Persen'],
            data: [
              for (var i = 0; i < orang.length; i++)
                [
                  '${i + 1}',
                  bersih(orang[i]),
                  '${masuk[orang[i]]}',
                  '${ikut[orang[i]]}',
                  '${(masuk[orang[i]]! * 100 / ikut[orang[i]]!).round()}%',
                ],
            ],
          ),
        ],
      ),
    );
    return doc.save();
  }

  void sertifikat() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => Sertifikat(
          prefs: widget.prefs,
          namaAwal: nama.where(hadir.contains).join('\n'),
          acaraAwal: acara.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Absensi')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextField(
              controller: acara,
              onChanged: (_) => simpan(),
              decoration: const InputDecoration(labelText: 'Nama kegiatan'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: input,
              minLines: 1,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: 'Tambah nama (bisa banyak, per baris)',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.add_rounded),
                  onPressed: tambah,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('Hadir ${hadir.length} / ${nama.length}'),
            for (final n in nama)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                title: Text(n),
                value: hadir.contains(n),
                onChanged: (v) {
                  setState(
                      () => v == true ? hadir.add(n) : hadir.remove(n));
                  simpan();
                },
                secondary: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () {
                    setState(() {
                      nama.remove(n);
                      hadir.remove(n);
                    });
                    simpan();
                  },
                ),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: daftarRekap,
              icon: const Icon(Icons.calendar_month_rounded),
              label: const Text('Rekap per tanggal'),
            ),
            const SizedBox(height: 8),
            if (nama.isNotEmpty) ...[
              FilledButton.tonalIcon(
                onPressed: simpanHariIni,
                icon: const Icon(Icons.save_rounded),
                label: const Text('Simpan absensi hari ini'),
              ),
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () =>
                    bukaPratinjau(context, 'absensi.pdf', susun),
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: const Text('Rekap PDF'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: hadir.isEmpty ? null : sertifikat,
                icon: const Icon(Icons.workspace_premium_rounded),
                label: const Text('Sertifikat untuk yang hadir'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
