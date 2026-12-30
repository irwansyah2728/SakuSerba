import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

Future<Directory> _folder() async {
  final dasar = await getApplicationDocumentsDirectory();
  return Directory('${dasar.path}/riwayat').create(recursive: true);
}

/// Daftar dokumen, yang terbaru di atas.
Future<List<File>> _daftar() async {
  final f = (await _folder()).listSync().whereType<File>().toList();
  f.sort((a, b) => b.lastModifiedSync().compareTo(a.lastModifiedSync()));
  return f;
}

/// Menyimpan salinan PDF. Paling banyak 50 dokumen.
Future<void> simpanRiwayat(String nama, Uint8List isi) async {
  try {
    await File('${(await _folder()).path}/$nama').writeAsBytes(isi);
    for (final lama in (await _daftar()).skip(50)) {
      await lama.delete();
    }
  } catch (_) {
    // riwayat gagal disimpan, pratinjau tetap jalan
  }
}

class RiwayatDokumen extends StatefulWidget {
  const RiwayatDokumen({super.key});

  @override
  State<RiwayatDokumen> createState() => _RiwayatDokumenState();
}

class _RiwayatDokumenState extends State<RiwayatDokumen> {
  List<File>? berkas;

  @override
  void initState() {
    super.initState();
    muat();
  }

  Future<void> muat() async {
    var hasil = <File>[];
    try {
      hasil = await _daftar();
    } catch (_) {}
    if (mounted) setState(() => berkas = hasil);
  }

  @override
  Widget build(BuildContext context) {
    final daftar = berkas;
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Dokumen')),
      body: daftar == null
          ? const Center(child: CircularProgressIndicator())
          : daftar.isEmpty
              ? const Center(child: Text('Belum ada PDF yang dibuat'))
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    for (final f in daftar)
                      Card(
                        child: ListTile(
                          leading: const Icon(Icons.picture_as_pdf_rounded),
                          title: Text(f.uri.pathSegments.last),
                          onTap: () => OpenFilex.open(f.path),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Kirim',
                                icon: const Icon(Icons.share_rounded),
                                onPressed: () => SharePlus.instance.share(
                                    ShareParams(files: [XFile(f.path)])),
                              ),
                              IconButton(
                                tooltip: 'Hapus',
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () async {
                                  await f.delete();
                                  await muat();
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
