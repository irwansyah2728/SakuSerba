import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'pratinjau.dart';

class FotoPdf extends StatefulWidget {
  const FotoPdf({super.key});

  @override
  State<FotoPdf> createState() => _FotoPdfState();
}

class _FotoPdfState extends State<FotoPdf> {
  final foto = <Uint8List>[];

  /// (label, lebar maksimal, mutu)
  static const ukuran = [
    ('Jernih', 2000.0, 90),
    ('Sedang', 1400.0, 75),
    ('File kecil', 1000.0, 55),
  ];
  int mutu = 1;

  Future<void> tambah({bool kamera = false}) async {
    final u = ukuran[mutu];
    final pemilih = ImagePicker();
    final pilih = <XFile>[];
    if (kamera) {
      final f = await pemilih.pickImage(
          source: ImageSource.camera, maxWidth: u.$2, imageQuality: u.$3);
      if (f != null) pilih.add(f);
    } else {
      pilih.addAll(await pemilih.pickMultiImage(
          maxWidth: u.$2, imageQuality: u.$3));
    }
    for (final f in pilih) {
      final data = await f.readAsBytes();
      if (!mounted) return;
      setState(() => foto.add(data));
    }
  }

  void geser(int i, int arah) =>
      setState(() => foto.insert(i + arah, foto.removeAt(i)));

  Future<Uint8List> susun() async {
    final doc = pw.Document();
    for (final f in foto) {
      final gambar = pw.MemoryImage(f);
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (_) => pw.Center(
            child: pw.Image(gambar, fit: pw.BoxFit.contain),
          ),
        ),
      );
    }
    return doc.save();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Foto ke PDF')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text('Ukuran foto (untuk foto yang ditambahkan sesudahnya)'),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (var i = 0; i < ukuran.length; i++)
                ChoiceChip(
                  label: Text(ukuran[i].$1),
                  selected: mutu == i,
                  onSelected: (_) => setState(() => mutu = i),
                ),
            ],
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: tambah,
            icon: const Icon(Icons.add_photo_alternate_rounded),
            label: const Text('Tambah dari galeri'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => tambah(kamera: true),
            icon: const Icon(Icons.photo_camera_rounded),
            label: const Text('Foto pakai kamera'),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < foto.length; i++)
            Card(
              child: ListTile(
                leading: Image.memory(foto[i],
                    width: 56, height: 56, fit: BoxFit.cover),
                title: Text('Halaman ${i + 1}'),
                subtitle: Text('${foto[i].length ~/ 1024} KB'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Naik',
                      icon: const Icon(Icons.arrow_upward_rounded),
                      onPressed: i == 0 ? null : () => geser(i, -1),
                    ),
                    IconButton(
                      tooltip: 'Turun',
                      icon: const Icon(Icons.arrow_downward_rounded),
                      onPressed:
                          i == foto.length - 1 ? null : () => geser(i, 1),
                    ),
                    IconButton(
                      tooltip: 'Buang',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () => setState(() => foto.removeAt(i)),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 12),
          if (foto.isNotEmpty)
            FilledButton(
              onPressed: () => bukaPratinjau(context, 'foto.pdf', susun),
              child: const Text('Buat PDF'),
            ),
        ],
      ),
    );
  }
}
