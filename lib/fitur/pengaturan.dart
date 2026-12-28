import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../setelan.dart';
import '../update.dart';
import 'cadangan.dart';

void bukaPengaturan(BuildContext context, Setelan setelan) {
  if (ModalRoute.of(context)?.isCurrent != true) return;
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => ListenableBuilder(
        listenable: setelan,
        builder: (_, __) => Pengaturan(setelan: setelan),
      ),
    ),
  );
}

class _InfoVersi extends StatefulWidget {
  const _InfoVersi();

  @override
  State<_InfoVersi> createState() => _InfoVersiState();
}

class _InfoVersiState extends State<_InfoVersi> {
  late final Future<PackageInfo> info = PackageInfo.fromPlatform();
  late Future<String?> terbaru = versiTerbaru();

  Future<void> cek() async {
    setState(() => terbaru = versiTerbaru());
    await cekUpdate(context, manual: true);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FutureBuilder<PackageInfo>(
          future: info,
          builder: (_, s) =>
              Text('Versi aplikasi: ${s.data?.version ?? '...'}'),
        ),
        const SizedBox(height: 4),
        FutureBuilder<String?>(
          future: terbaru,
          builder: (_, s) => Text(
            s.connectionState != ConnectionState.done
                ? 'Versi update: memeriksa...'
                : 'Versi update: ${s.data ?? 'tidak bisa dicek'}',
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: cek,
          icon: const Icon(Icons.system_update_rounded),
          label: const Text('Cek update'),
        ),
      ],
    );
  }
}

class _AturPin extends StatefulWidget {
  const _AturPin({required this.setelan});
  final Setelan setelan;

  @override
  State<_AturPin> createState() => _AturPinState();
}

class _AturPinState extends State<_AturPin> {
  Future<String?> minta(String judul) {
    var isi = '';
    return showDialog<String>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(judul),
        content: TextField(
          autofocus: true,
          obscureText: true,
          maxLength: 4,
          keyboardType: TextInputType.number,
          onChanged: (v) => isi = v,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, isi),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void kabari(String teks) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));

  Future<void> ubah() async {
    final prefs = widget.setelan.prefs;
    final lama = prefs.getString('pin');
    if (lama != null) {
      final isi = await minta('Masukkan PIN lama');
      if (isi == null || !mounted) return;
      if (isi != lama) {
        kabari('PIN salah');
        return;
      }
      await prefs.remove('pin');
      if (mounted) setState(() {});
      return;
    }
    final baru = await minta('PIN baru (4 angka)');
    if (baru == null || !mounted) return;
    if (!RegExp(r'^[0-9]{4}$').hasMatch(baru)) {
      kabari('PIN harus 4 angka');
      return;
    }
    final ulang = await minta('Ulangi PIN');
    if (ulang == null || !mounted) return;
    if (ulang != baru) {
      kabari('PIN tidak sama');
      return;
    }
    await prefs.setString('pin', baru);
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final aktif = widget.setelan.prefs.getString('pin') != null;
    return FilledButton.icon(
      onPressed: ubah,
      icon: Icon(aktif ? Icons.lock_open_rounded : Icons.lock_rounded),
      label: Text(aktif ? 'Matikan PIN' : 'Pasang PIN'),
    );
  }
}

const _linkUnduh =
    'https://github.com/irwansyah2728/SakuSerba/releases/latest/download/SakuSerba.apk';

class Pengaturan extends StatelessWidget {
  const Pengaturan({super.key, required this.setelan});
  final Setelan setelan;

  Widget kelompok(BuildContext context, String judul, List<Widget> isi) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              judul,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: isi,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget kontak(IconData ikon, String judul, String info, String alamat) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(ikon),
      title: Text(judul),
      subtitle: Text(info),
      trailing: const Icon(Icons.open_in_new_rounded, size: 18),
      onTap: () => launchUrl(
        Uri.parse(alamat),
        mode: LaunchMode.externalApplication,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          kelompok(context, 'Keamanan', [_AturPin(setelan: setelan)]),
          kelompok(context, 'Tentang pembuat', [
            const Text('Dibuat oleh'),
            const Text(
              'Muhammad Irwansyah Abdillah',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            kontak(Icons.chat_rounded, 'WhatsApp', '085122630874',
                'https://wa.me/6285122630874'),
            kontak(Icons.camera_alt_rounded, 'Instagram', '@1rwansyah28',
                'https://www.instagram.com/1rwansyah28'),
            kontak(Icons.music_note_rounded, 'TikTok', '@irwwn_21',
                'https://www.tiktok.com/@irwwn_21'),
          ]),
          kelompok(context, 'Bagikan aplikasi', [
            kontak(
              Icons.share_rounded,
              'Bagikan lewat WhatsApp',
              'Kirim link unduh ke teman',
              'https://wa.me/?text=${Uri.encodeComponent('Coba aplikasi SakuSerba: $_linkUnduh')}',
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.link_rounded),
              title: const Text('Salin link unduh'),
              trailing: const Icon(Icons.copy_rounded, size: 18),
              onTap: () async {
                final pesan = ScaffoldMessenger.of(context);
                await Clipboard.setData(const ClipboardData(text: _linkUnduh));
                pesan.showSnackBar(
                  const SnackBar(content: Text('Link sudah disalin')),
                );
              },
            ),
          ]),
          kelompok(context, 'Backup data', [Cadangan(setelan: setelan)]),
          kelompok(context, 'Tampilan', [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mode gelap'),
              value: setelan.gelap,
              onChanged: setelan.ubahGelap,
            ),
            const SizedBox(height: 8),
            const Text('Warna tema'),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (var i = 0; i < daftarWarna.length; i++)
                  InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => setelan.ubahWarna(i),
                    child: CircleAvatar(
                      backgroundColor: daftarWarna[i],
                      child: setelan.indeksWarna == i
                          ? const Icon(Icons.check_rounded,
                              color: Colors.white)
                          : null,
                    ),
                  ),
              ],
            ),
          ]),
          kelompok(context, 'Versi aplikasi & update', const [_InfoVersi()]),
        ],
      ),
    );
  }
}
