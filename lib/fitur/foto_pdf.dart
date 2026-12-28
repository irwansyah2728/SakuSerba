import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

class FotoPdf extends StatefulWidget {
  const FotoPdf({super.key});

  @override
  State<FotoPdf> createState() => _FotoPdfState();
}

class _FotoPdfState extends State<FotoPdf> {
  final foto = <Uint8List>[];

  Future<void> tambah() async {
    final pilih = await ImagePicker()
        .pickMultiImage(maxWidth: 1600, imageQuality: 85);
    for (final f in pilih) {
      final data = await f.readAsBytes();
      if (!mounted) return;
      setState(() => foto.add(data));
    }
  }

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

  void buat() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Pratinjau')),
          body: PdfPreview(pdfFileName: 'foto.pdf', build: (_) => susun()),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Foto ke PDF')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          FilledButton.icon(
            onPressed: tambah,
            icon: const Icon(Icons.add_photo_alternate_rounded),
            label: const Text('Tambah foto'),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < foto.length; i++)
            Card(
              child: ListTile(
                leading: Image.memory(foto[i],
                    width: 56, height: 56, fit: BoxFit.cover),
                title: Text('Halaman ${i + 1}'),
                trailing: IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => setState(() => foto.removeAt(i)),
                ),
              ),
            ),
          const SizedBox(height: 12),
          if (foto.isNotEmpty)
            FilledButton(onPressed: buat, child: const Text('Buat PDF')),
        ],
      ),
    );
  }
}
