import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:shared_preferences/shared_preferences.dart';
import 'desain.dart';
import 'pratinjau.dart';
import 'simpan.dart';

/// Angka menjadi tulisan, contoh 1500 = seribu lima ratus.
String terbilang(int n) {
  const s = [
    '', 'satu', 'dua', 'tiga', 'empat', 'lima', 'enam', 'tujuh', 'delapan', //
    'sembilan', 'sepuluh', 'sebelas',
  ];
  String sambung(String a, int sisa) =>
      sisa == 0 ? a : '$a ${terbilang(sisa)}';
  if (n < 12) return s[n];
  if (n < 20) return '${s[n - 10]} belas';
  if (n < 100) return sambung('${s[n ~/ 10]} puluh', n % 10);
  if (n < 200) return sambung('seratus', n - 100);
  if (n < 1000) return sambung('${s[n ~/ 100]} ratus', n % 100);
  if (n < 2000) return sambung('seribu', n - 1000);
  if (n < 1000000) return sambung('${terbilang(n ~/ 1000)} ribu', n % 1000);
  if (n < 1000000000) {
    return sambung('${terbilang(n ~/ 1000000)} juta', n % 1000000);
  }
  if (n < 1000000000000) {
    return sambung('${terbilang(n ~/ 1000000000)} miliar', n % 1000000000);
  }
  return sambung(
      '${terbilang(n ~/ 1000000000000)} triliun', n % 1000000000000);
}

class _Barang {
  _Barang(this.nama, this.jumlah, this.harga);
  final String nama;
  final int jumlah;
  final int harga;
  int get total => jumlah * harga;
}

class Nota extends StatefulWidget {
  const Nota({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<Nota> createState() => _NotaState();
}

class _NotaState extends State<Nota> {
  late final toko =
      TextEditingController(text: widget.prefs.getString('notaToko') ?? '');
  late final alamat =
      TextEditingController(text: widget.prefs.getString('notaAlamat') ?? '');
  late String? logo = widget.prefs.getString('notaLogo');
  final pembeli = TextEditingController();
  final bayar = TextEditingController();
  final barang = <_Barang>[];

  int get total => barang.fold(0, (t, b) => t + b.total);

  @override
  void dispose() {
    toko.dispose();
    alamat.dispose();
    pembeli.dispose();
    bayar.dispose();
    super.dispose();
  }

  Future<void> pilihLogo() async {
    final file = await ImagePicker()
        .pickImage(source: ImageSource.gallery, maxWidth: 400);
    if (file == null) return;
    final data = base64Encode(await file.readAsBytes());
    await widget.prefs.setString('notaLogo', data);
    if (mounted) setState(() => logo = data);
  }

  Future<void> tambahBarang() async {
    var nama = '';
    var jumlah = 1;
    var harga = 0;
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Tambah barang'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                decoration: const InputDecoration(labelText: 'Nama barang'),
                onChanged: (v) => nama = v.trim(),
              ),
              const SizedBox(height: 12),
              TextField(
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Jumlah (kosong = 1)'),
                onChanged: (v) => jumlah = v.isEmpty ? 1 : angka(v),
              ),
              const SizedBox(height: 12),
              TextField(
                keyboardType: TextInputType.number,
                decoration:
                    const InputDecoration(labelText: 'Harga satuan (Rp)'),
                onChanged: (v) => harga = angka(v),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
    if (ok != true || nama.isEmpty || jumlah <= 0 || !mounted) return;
    setState(() => barang.add(_Barang(nama, jumlah, harga)));
  }

  /// Menyimpan nota ke riwayat, paling banyak 100.
  void catat(int nomor, DateTime tanggal) {
    final data = bacaData(widget.prefs, 'notaRiwayat')
      ..removeWhere((r) => r['no'] == nomor);
    data.insert(0, {
      'no': nomor,
      't': tanggal.millisecondsSinceEpoch,
      'p': pembeli.text,
      'u': bayar.text,
      'b': [
        for (final b in barang) [b.nama, b.jumlah, b.harga],
      ],
      'total': total,
    });
    tulisData(widget.prefs, 'notaRiwayat', data.take(100).toList());
  }

  void bukaRiwayat() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => StatefulBuilder(
        builder: (lembar, segar) {
          final data = bacaData(widget.prefs, 'notaRiwayat');
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                if (data.isEmpty) const Text('Belum ada nota'),
                for (var i = 0; i < data.length; i++)
                  ListTile(
                    title: Text('No. ${data[i]['no']}  '
                        '${rupiah(data[i]['total'] as int)}'),
                    subtitle: Text(
                        '${tanggalPanjang(DateTime.fromMillisecondsSinceEpoch(data[i]['t'] as int))}'
                        '  ${data[i]['p']}'),
                    onTap: () {
                      Navigator.pop(lembar);
                      bukaLama(data[i]);
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () {
                        data.removeAt(i);
                        tulisData(widget.prefs, 'notaRiwayat', data);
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

  /// Mengisi ulang form dengan nota lama lalu menampilkannya.
  void bukaLama(Map<String, dynamic> r) {
    setState(() {
      pembeli.text = r['p'] as String;
      bayar.text = r['u'] as String;
      barang
        ..clear()
        ..addAll([
          for (final b in (r['b'] as List).cast<List<dynamic>>())
            _Barang(b[0] as String, b[1] as int, b[2] as int),
        ]);
    });
    final nomor = r['no'] as int;
    final tanggal = DateTime.fromMillisecondsSinceEpoch(r['t'] as int);
    bukaPratinjau(context, 'nota-$nomor.pdf', () => susun(nomor, tanggal));
  }

  Future<void> buat() async {
    if (barang.isEmpty) {
      pesanSingkat(context, 'Tambah minimal satu barang');
      return;
    }
    final nomor = (widget.prefs.getInt('notaNomor') ?? 0) + 1;
    await widget.prefs.setInt('notaNomor', nomor);
    await widget.prefs.setString('notaToko', toko.text);
    await widget.prefs.setString('notaAlamat', alamat.text);
    if (!mounted) return;
    final tanggal = DateTime.now();
    catat(nomor, tanggal);
    bukaPratinjau(context, 'nota-$nomor.pdf', () => susun(nomor, tanggal));
  }

  Future<Uint8List> susun(int nomor, DateTime tanggal) async {
    final doc = pw.Document();
    final data = logo ?? widget.prefs.getString('logoSaya');
    final gambar = data == null ? null : pw.MemoryImage(base64Decode(data));
    final tinggi = tinggiLogo(widget.prefs, const [60, 80, 100]);
    final dibayar = angka(bayar.text);
    pw.Widget baris(String kiri, String kanan, {bool tebal = false}) {
      final gaya = tebal
          ? pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13)
          : const pw.TextStyle(fontSize: 11);
      return pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(kiri, style: gaya),
          pw.Text(kanan, style: gaya),
        ],
      );
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a5,
        build: (_) => [
          if (gambar != null)
            pw.Center(child: pw.Image(gambar, height: tinggi)),
          pw.Center(
            child: pw.Text(
              toko.text.isEmpty ? 'NOTA' : toko.text,
              style:
                  pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
            ),
          ),
          if (alamat.text.isNotEmpty)
            pw.Center(child: pw.Text(alamat.text)),
          pw.Divider(),
          baris('No. $nomor', tanggalPanjang(tanggal)),
          if (pembeli.text.isNotEmpty) pw.Text('Pembeli: ${pembeli.text}'),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: ['Barang', 'Jml', 'Harga', 'Total'],
            data: [
              for (final b in barang)
                [b.nama, '${b.jumlah}', rupiah(b.harga), rupiah(b.total)],
            ],
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold),
            cellStyle: const pw.TextStyle(fontSize: 10),
            columnWidths: const {
              0: pw.FlexColumnWidth(3),
              1: pw.FlexColumnWidth(1),
              2: pw.FlexColumnWidth(2),
              3: pw.FlexColumnWidth(2),
            },
          ),
          pw.SizedBox(height: 10),
          baris('TOTAL', rupiah(total), tebal: true),
          if (total > 0)
            pw.Text('Terbilang: ${terbilang(total)} rupiah',
                style: pw.TextStyle(
                    fontSize: 10, fontStyle: pw.FontStyle.italic)),
          if (dibayar > 0) ...[
            baris('Bayar', rupiah(dibayar)),
            baris(
              dibayar >= total ? 'Kembali' : 'Kurang',
              rupiah((dibayar - total).abs()),
            ),
          ],
          pw.SizedBox(height: 20),
          pw.Center(child: pw.Text('Terima kasih')),
        ],
      ),
    );
    return doc.save();
  }

  Widget isian(TextEditingController c, String label,
      {TextInputType? tipe}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: c,
        keyboardType: tipe,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nota'),
        actions: [
          IconButton(
            tooltip: 'Riwayat nota',
            icon: const Icon(Icons.history_rounded),
            onPressed: bukaRiwayat,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            isian(toko, 'Nama toko'),
            isian(alamat, 'Alamat / no. HP toko'),
            OutlinedButton.icon(
              onPressed: pilihLogo,
              icon: const Icon(Icons.image_rounded),
              label: Text(logo == null ? 'Pilih logo' : 'Ganti logo'),
            ),
            const SizedBox(height: 12),
            PilihUkuranLogo(prefs: widget.prefs),
            isian(pembeli, 'Nama pembeli'),
            for (var i = 0; i < barang.length; i++)
              Card(
                child: ListTile(
                  title: Text(barang[i].nama),
                  subtitle: Text(
                      '${barang[i].jumlah} x ${rupiah(barang[i].harga)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => setState(() => barang.removeAt(i)),
                  ),
                ),
              ),
            OutlinedButton.icon(
              onPressed: tambahBarang,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah barang'),
            ),
            const SizedBox(height: 12),
            Text(
              'Total: ${rupiah(total)}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            isian(bayar, 'Uang dibayar (boleh kosong)',
                tipe: TextInputType.number),
            FilledButton.icon(
              onPressed: buat,
              icon: const Icon(Icons.picture_as_pdf_rounded),
              label: const Text('Buat nota'),
            ),
          ],
        ),
      ),
    );
  }
}
