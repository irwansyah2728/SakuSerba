import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../layanan_ai.dart';
import 'simpan.dart';

class AsistenAi extends StatefulWidget {
  const AsistenAi({super.key, required this.prefs, this.awal = ''});
  final SharedPreferences prefs;

  /// Isi awal kotak pesan.
  final String awal;

  @override
  State<AsistenAi> createState() => _AsistenAiState();
}

class _AsistenAiState extends State<AsistenAi> {
  late final input = TextEditingController(text: widget.awal);
  final gulir = ScrollController();
  final pesan = <Map<String, String>>[];
  bool menunggu = false;
  int? sisa;

  @override
  void initState() {
    super.initState();
    pesan.addAll(ubahBentuk(bacaData(widget.prefs, 'aiObrolan')));
  }

  List<Map<String, String>> ubahBentuk(List<dynamic> data) => [
        for (final p in data)
          {
            'role': '${(p as Map)['role']}',
            'content': '${p['content']}',
          },
      ];

  void simpanObrolan() => tulisData(widget.prefs, 'aiObrolan',
      [for (final p in pesan) Map<String, dynamic>.from(p)]);

  /// Memindahkan obrolan sekarang ke riwayat (paling banyak 20).
  void arsipkan() {
    if (pesan.isEmpty) return;
    final lama = bacaData(widget.prefs, 'aiRiwayat');
    lama.insert(0, {'pesan': List.of(pesan)});
    tulisData(widget.prefs, 'aiRiwayat', lama.take(20).toList());
  }

  void obrolanBaru() {
    arsipkan();
    setState(pesan.clear);
    simpanObrolan();
  }

  void bukaRiwayat() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => StatefulBuilder(
        builder: (lembar, segar) {
          final data = bacaData(widget.prefs, 'aiRiwayat');
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              children: [
                if (data.isEmpty) const Text('Belum ada riwayat obrolan'),
                for (var i = 0; i < data.length; i++)
                  ListTile(
                    title: Text(
                      ubahBentuk(data[i]['pesan'] as List).first['content']!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    onTap: () {
                      final isi = ubahBentuk(data[i]['pesan'] as List);
                      data.removeAt(i);
                      tulisData(widget.prefs, 'aiRiwayat', data);
                      arsipkan();
                      Navigator.pop(lembar);
                      setState(() {
                        pesan
                          ..clear()
                          ..addAll(isi);
                      });
                      simpanObrolan();
                      keBawah();
                    },
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline_rounded),
                      onPressed: () {
                        data.removeAt(i);
                        tulisData(widget.prefs, 'aiRiwayat', data);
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

  static const contoh = {
    'Ringkas': 'Ringkas teks ini: ',
    'Terjemah': 'Terjemahkan ke bahasa Inggris: ',
    'Caption': 'Buatkan caption Instagram tentang ',
    'Surat': 'Buatkan surat izin untuk ',
  };

  @override
  void dispose() {
    input.dispose();
    gulir.dispose();
    super.dispose();
  }

  void keBawah() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (gulir.hasClients) {
        gulir.animateTo(
          0,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void gagal(String teksGagal, String teksAsli) {
    pesan.removeLast();
    input.text = teksAsli;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(teksGagal)));
  }

  Future<void> kirim() async {
    final teks = input.text.trim();
    if (teks.isEmpty || menunggu) return;
    if (teks.length > 4000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Teks terlalu panjang (maks 4000 huruf).')),
      );
      return;
    }
    setState(() {
      pesan.add({'role': 'user', 'content': teks});
      menunggu = true;
    });
    input.clear();
    keBawah();
    try {
      final riwayat = [
        for (final p in pesan.skip(max(0, pesan.length - 8)))
          {
            'role': p['role'],
            'content': p['content']!.substring(
              0,
              min(4000, p['content']!.length),
            ),
          },
      ];
      final r = await http
          .post(
            Uri.parse(serverAi),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'id': idAi(widget.prefs), 'pesan': riwayat}),
          )
          .timeout(const Duration(seconds: 45));
      final data =
          jsonDecode(utf8.decode(r.bodyBytes)) as Map<String, dynamic>;
      if (!mounted) return;
      setState(() {
        final jawab = data['jawab'];
        if (r.statusCode == 200 && jawab is String) {
          pesan.add({'role': 'assistant', 'content': jawab});
          sisa = data['sisa'] as int?;
          simpanObrolan();
        } else {
          gagal('${data['error'] ?? 'AI gagal menjawab.'}', teks);
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => gagal('Gagal terhubung. Cek internet kamu.', teks));
    } finally {
      if (mounted) {
        setState(() => menunggu = false);
        keBawah();
      }
    }
  }

  Widget gelembung(Map<String, String> p) {
    final saya = p['role'] == 'user';
    final warna = Theme.of(context).colorScheme;
    return Align(
      alignment: saya ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .82,
        ),
        decoration: BoxDecoration(
          color: saya ? warna.primaryContainer : warna.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SelectableText(
              p['content']!,
              style: TextStyle(
                color: saya ? warna.onPrimaryContainer : warna.onSurface,
              ),
            ),
            if (!saya)
              IconButton(
                tooltip: 'Salin',
                visualDensity: VisualDensity.compact,
                icon: const Icon(Icons.copy_rounded, size: 18),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: p['content']!));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Jawaban disalin')),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asisten AI'),
        actions: [
          if (sisa != null)
            Center(child: Text('Sisa $sisa')),
          IconButton(
            tooltip: 'Obrolan baru',
            icon: const Icon(Icons.add_comment_rounded),
            onPressed: menunggu ? null : obrolanBaru,
          ),
          IconButton(
            tooltip: 'Riwayat obrolan',
            icon: const Icon(Icons.history_rounded),
            onPressed: menunggu ? null : bukaRiwayat,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: pesan.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(30),
                        child: Text(
                          'Mau tanya apa?\n\nPesan dikirim lewat internet ke '
                          'layanan AI. Jangan kirim kata sandi atau data '
                          'rahasia. Jawaban AI bisa salah.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.builder(
                      controller: gulir,
                      reverse: true,
                      padding: const EdgeInsets.all(16),
                      itemCount: pesan.length,
                      itemBuilder: (_, i) =>
                          gelembung(pesan[pesan.length - 1 - i]),
                    ),
            ),
            if (menunggu) const LinearProgressIndicator(),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  for (final c in contoh.entries)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(c.key),
                        onPressed: () => input.text = c.value,
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: TextField(
                controller: input,
                minLines: 1,
                maxLines: 5,
                decoration: InputDecoration(
                  hintText: 'Tulis pesan',
                  suffixIcon: IconButton(
                    tooltip: 'Kirim',
                    icon: const Icon(Icons.send_rounded),
                    onPressed: menunggu ? null : kirim,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
