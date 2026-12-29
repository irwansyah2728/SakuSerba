import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';
import '../laporan.dart';
import '../setelan.dart';
import '../tema.dart';
import '../update.dart';

/// Info aplikasi dan pembuatnya, dengan video sebagai banner.
class Tentang extends StatefulWidget {
  const Tentang({super.key, required this.setelan});
  final Setelan setelan;

  @override
  State<Tentang> createState() => _TentangState();
}

class _TentangState extends State<Tentang> {
  final video = VideoPlayerController.asset('assets/video/pembuat.mp4');
  bool siap = false;

  @override
  void initState() {
    super.initState();
    mulai();
  }

  Future<void> mulai() async {
    try {
      await video.initialize();
      await video.setLooping(true);
      await video.setVolume(0);
      await video.play();
      if (mounted) setState(() => siap = true);
    } catch (_) {
      // video tidak bisa diputar, latar tetap hitam
    }
  }

  @override
  void dispose() {
    video.dispose();
    super.dispose();
  }

  Widget bulat(Widget ikon, String label, VoidCallback ketuk) {
    return Expanded(
      child: Column(
        children: [
          Material(
            color: const Color(0xFFF0F1F4),
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: ketuk,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: Center(child: ikon),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  void buka(String alamat) =>
      launchUrl(Uri.parse(alamat), mode: LaunchMode.externalApplication);

  Widget judulKelompok(String teks) => Padding(
        padding: const EdgeInsets.fromLTRB(8, 22, 8, 8),
        child: Text(teks,
            style: const TextStyle(
                color: Colors.white60, fontWeight: FontWeight.w800)),
      );

  Widget ikonKotak(IconData ikon) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF777C84),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(ikon, size: 22, color: Colors.white),
      );

  Widget kartuProfil() {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              // seluruh gambar video tampil, tidak dipotong
              AspectRatio(
                aspectRatio: siap ? video.value.aspectRatio : 16 / 9,
                child: siap
                    ? VideoPlayer(video)
                    : const ColoredBox(color: Colors.black),
              ),
              const Positioned(
                left: 16,
                bottom: -36,
                child: CircleAvatar(
                  radius: 42,
                  backgroundColor: Color(0xFF11141C),
                  child: CircleAvatar(
                    radius: 39,
                    backgroundImage: AssetImage('assets/pembuat.jpg'),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 48),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Muhammad Irwansyah Abdillah',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
                ),
                Text('Pembuat SakuSerba',
                    style: TextStyle(color: Colors.white60)),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              bulat(const FaIcon(FontAwesomeIcons.whatsapp,
                  size: 25, color: Color(0xFF16181D)),
                  'WhatsApp',
                  () => buka('https://wa.me/6285122630874')),
              bulat(const FaIcon(FontAwesomeIcons.instagram,
                  size: 25, color: Color(0xFF16181D)),
                  'Instagram',
                  () => buka('https://www.instagram.com/1rwansyah28')),
              bulat(const FaIcon(FontAwesomeIcons.tiktok,
                  size: 25, color: Color(0xFF16181D)),
                  'TikTok',
                  () => buka('https://www.tiktok.com/@irwwn_21')),
              bulat(
                  const FaIcon(FontAwesomeIcons.shareNodes,
                  size: 25, color: Color(0xFF16181D)),
                  'Bagikan',
                  () => buka(
                      'https://wa.me/?text=${Uri.encodeComponent('Coba aplikasi SakuSerba: https://github.com/irwansyah2728/SakuSerba/releases/latest/download/SakuSerba.apk')}')),
            ],
          ),
          const SizedBox(height: 18),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final prefs = widget.setelan.prefs;
    return Theme(
      data: buatTema(widget.setelan.warna, Brightness.dark),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Info SakuSerba'),
          centerTitle: true,
        ),
        // Builder supaya isi halaman memakai tema gelap di atas
        body: Builder(
          builder: (context) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              kartuProfil(),
              judulKelompok('Pembaruan'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: ikonKotak(Icons.cloud_download_outlined),
                      title: const Text('Cari versi baru'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          cekUpdate(context, manual: true, prefs: prefs),
                    ),
                    const Divider(height: 1, indent: 72),
                    SwitchListTile(
                      secondary: ikonKotak(Icons.notifications_none_rounded),
                      title: const Text('Beri tahu saat ada pembaruan'),
                      value: prefs.getBool('beriTahuUpdate') ?? true,
                      activeThumbColor: Colors.white,
                      activeTrackColor: const Color(0xFF30D158),
                      onChanged: (v) async {
                        await prefs.setBool('beriTahuUpdate', v);
                        if (mounted) setState(() {});
                      },
                    ),
                  ],
                ),
              ),
              judulKelompok('Laporan'),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: ikonKotak(Icons.error_outline_rounded),
                      title: const Text('Laporkan masalah'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => buka(
                          'https://wa.me/6285122630874?text=${Uri.encodeComponent('Laporan masalah SakuSerba: ')}'),
                    ),
                    const Divider(height: 1, indent: 72),
                    PopupMenuButton<int>(
                      tooltip: 'Laporan crash',
                      onSelected: (v) async {
                        await prefs.setInt('lapor', v);
                        if (v == 2) await prefs.remove('crashTunda');
                        if (v == 0) Laporan.kirim(prefs);
                        if (mounted) setState(() {});
                      },
                      itemBuilder: (_) => [
                        for (var i = 0; i < Laporan.pilihan.length; i++)
                          CheckedPopupMenuItem(
                            value: i,
                            checked: Laporan.mode(prefs) == i,
                            child: Text(Laporan.pilihan[i]),
                          ),
                      ],
                      child: ListTile(
                        leading: ikonKotak(Icons.bug_report_outlined),
                        title: const Text('Laporan crash'),
                        subtitle: Text(Laporan.pilihan[Laporan.mode(prefs)]),
                        trailing: const Icon(Icons.unfold_more_rounded),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
