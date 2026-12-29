import 'dart:convert';
import 'dart:io';
import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../pengingat.dart';
import '../setelan.dart';
import 'pratinjau.dart';
import 'simpan.dart';

/// PIN dan penanda perangkat tidak ikut dicadangkan.
const _tidakIkut = ['pin', 'idAi', 'crashTunda'];

class Cadangan extends StatelessWidget {
  const Cadangan({super.key, required this.setelan});
  final Setelan setelan;

  Future<void> simpan(BuildContext context) async {
    final p = setelan.prefs;
    final isi = <String, Object?>{
      for (final k in p.getKeys())
        if (!_tidakIkut.contains(k)) k: p.get(k),
    };
    try {
      final folder = await getTemporaryDirectory();
      final file =
          File('${folder.path}/SakuSerba-backup-${hari(DateTime.now())}.json');
      await file.writeAsString(jsonEncode({'app': 'SakuSerba', 'data': isi}));
      await SharePlus.instance
          .share(ShareParams(files: [XFile(file.path)]));
      await p.setInt('backupTerakhir', DateTime.now().millisecondsSinceEpoch);
    } catch (_) {
      if (context.mounted) pesanSingkat(context, 'Gagal membuat backup');
    }
  }

  Future<void> pulihkan(BuildContext context) async {
    try {
      final file = await openFile();
      if (file == null) return;
      final json = jsonDecode(await file.readAsString());
      if (json is! Map || json['app'] != 'SakuSerba' || json['data'] is! Map) {
        throw const FormatException();
      }
      if (!context.mounted) return;
      final ok = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
          title: const Text('Pulihkan data?'),
          content: const Text(
              'Data di HP ini akan diganti dengan isi file backup.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              child: const Text('Pulihkan'),
            ),
          ],
        ),
      );
      if (ok != true) return;
      final p = setelan.prefs;
      for (final e in (json['data'] as Map).entries) {
        final k = e.key as String;
        final v = e.value;
        if (_tidakIkut.contains(k)) continue;
        if (v is bool) await p.setBool(k, v);
        if (v is int) await p.setInt(k, v);
        if (v is double) await p.setDouble(k, v);
        if (v is String) await p.setString(k, v);
        if (v is List) await p.setStringList(k, v.cast<String>());
      }
      await Pengingat.sinkron(p);
      setelan.muatUlang();
      if (context.mounted) pesanSingkat(context, 'Data sudah dipulihkan');
    } catch (_) {
      if (context.mounted) {
        pesanSingkat(context, 'File bukan backup SakuSerba');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.upload_file_rounded),
          title: const Text('Backup data'),
          subtitle: const Text('Kirim ke WA atau simpan ke Drive'),
          onTap: () => simpan(context),
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.restore_rounded),
          title: const Text('Pulihkan data'),
          subtitle: const Text('Pilih file backup'),
          onTap: () => pulihkan(context),
        ),
      ],
    );
  }
}
