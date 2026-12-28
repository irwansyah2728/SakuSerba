import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'ai.dart';
import 'pratinjau.dart';

class SuaraTeks extends StatefulWidget {
  const SuaraTeks({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<SuaraTeks> createState() => _SuaraTeksState();
}

class _SuaraTeksState extends State<SuaraTeks> {
  final suara = SpeechToText();
  final teks = TextEditingController();
  bool aktif = false;
  bool siap = false;

  /// Teks sebelum sesi dengar yang sedang berjalan.
  String dasar = '';

  @override
  void dispose() {
    aktif = false;
    suara.cancel();
    teks.dispose();
    super.dispose();
  }

  Future<void> mulai() async {
    try {
      siap = siap ||
          await suara.initialize(
            onStatus: (s) {
              // pengenal suara Android berhenti sendiri saat hening
              if (s == 'done' && aktif) {
                Future.delayed(const Duration(milliseconds: 300), dengar);
              }
            },
            onError: (e) {
              if (e.permanent && mounted && e.errorMsg.contains('permission')) {
                setState(() => aktif = false);
                pesanSingkat(context, 'Izinkan mikrofon di pengaturan HP');
              }
            },
          );
    } catch (_) {
      siap = false;
    }
    if (!mounted) return;
    if (!siap) {
      pesanSingkat(context, 'Pengenal suara tidak tersedia / izin ditolak');
      return;
    }
    setState(() => aktif = true);
    dengar();
  }

  Future<void> dengar() async {
    if (!mounted || !aktif || suara.isListening) return;
    dasar = teks.text.trim();
    try {
      await suara.listen(
        onResult: (r) {
          if (!mounted) return;
          teks.text = '$dasar ${r.recognizedWords}'.trim();
        },
        listenOptions: SpeechListenOptions(
          localeId: 'id_ID',
          listenFor: const Duration(minutes: 1),
          pauseFor: const Duration(seconds: 5),
          listenMode: ListenMode.dictation,
        ),
      );
    } catch (_) {
      if (mounted) setState(() => aktif = false);
    }
  }

  Future<void> berhenti() async {
    setState(() => aktif = false);
    await suara.stop();
  }

  Future<void> ringkas() async {
    if (aktif) await berhenti();
    if (!mounted) return;
    var isi = 'Ringkas teks ini: ${teks.text.trim()}';
    if (isi.length > 4000) {
      isi = isi.substring(0, 4000);
      pesanSingkat(context, 'Teks dipotong, AI maksimal 4000 huruf');
    }
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => AsistenAi(prefs: widget.prefs, awal: isi),
      ),
    );
  }

  void simpanCatatan() {
    final t = teks.text.trim();
    if (t.isEmpty) return;
    final isi = widget.prefs.getStringList('catatan') ?? [];
    widget.prefs.setStringList('catatan', [t, ...isi]);
    pesanSingkat(context, 'Disimpan ke Catatan');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Suara ke Teks')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            FilledButton.icon(
              onPressed: aktif ? berhenti : mulai,
              icon: Icon(aktif ? Icons.stop_rounded : Icons.mic_rounded),
              label: Text(aktif ? 'Berhenti' : 'Mulai bicara'),
            ),
            if (aktif) ...[
              const SizedBox(height: 8),
              const LinearProgressIndicator(),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: teks,
              readOnly: aktif,
              minLines: 8,
              maxLines: 20,
              decoration: const InputDecoration(
                hintText: 'Hasil suara muncul di sini',
              ),
            ),
            const SizedBox(height: 12),
            ValueListenableBuilder(
              valueListenable: teks,
              builder: (_, nilai, __) {
                final kosong = nilai.text.trim().isEmpty;
                return Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ActionChip(
                      avatar: const Icon(Icons.auto_awesome_rounded),
                      label: const Text('Ringkas dengan AI'),
                      onPressed: kosong ? null : ringkas,
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.sticky_note_2_rounded),
                      label: const Text('Simpan'),
                      onPressed: kosong ? null : simpanCatatan,
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.copy_rounded),
                      label: const Text('Salin'),
                      onPressed: kosong
                          ? null
                          : () {
                              Clipboard.setData(
                                  ClipboardData(text: teks.text));
                              pesanSingkat(context, 'Teks disalin');
                            },
                    ),
                    ActionChip(
                      avatar: const Icon(Icons.share_rounded),
                      label: const Text('Bagikan'),
                      onPressed: kosong
                          ? null
                          : () => SharePlus.instance
                              .share(ShareParams(text: teks.text)),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
