import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Potongan dokumen untuk diekspor ke Word.
String judulWord(String t) => '<h3 style="text-align:center">${_aman(t)}</h3>';
String subWord(String t) => '<p><b>${_aman(t)}</b></p>';
String teksWord(String t) => [
      for (final p in t.split('\n'))
        if (p.trim().isNotEmpty)
          '<p style="text-align:justify">${_aman(p.trim())}</p>',
    ].join();
String kananWord(String t) =>
    '<p style="text-align:right">${_aman(t).replaceAll('\n', '<br>')}</p>';
const halamanBaruWord = '<br style="page-break-before:always">';

String _aman(String s) => const HtmlEscape().convert(s);

/// Membuat file .doc yang bisa diedit di Word atau WPS, lalu dibagikan.
Future<void> eksporWord(String nama, String isi) async {
  final folder = await getTemporaryDirectory();
  final file = File('${folder.path}/$nama.doc');
  await file.writeAsString(
    '\uFEFF<html><head><meta charset="utf-8"><style>'
    'body{font-family:"Times New Roman";font-size:12pt;line-height:1.5}'
    '</style></head><body>$isi</body></html>',
  );
  await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
}
