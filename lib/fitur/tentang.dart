import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:video_player/video_player.dart';

/// Tentang pembuat, dengan video di bagian atas.
class Tentang extends StatefulWidget {
  const Tentang({super.key});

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

  Widget kontak(IconData ikon, String judul, String info, String alamat) {
    return Card(
      color: Colors.white.withValues(alpha: 0.1),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        iconColor: Colors.white,
        textColor: Colors.white,
        leading: Icon(ikon),
        title: Text(judul),
        subtitle: Text(info),
        trailing: const Icon(Icons.open_in_new_rounded, size: 18),
        onTap: () => launchUrl(
          Uri.parse(alamat),
          mode: LaunchMode.externalApplication,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Tentang pembuat'),
      ),
      body: SafeArea(
        child: ListView(
          children: [
            // seluruh gambar video tampil, tidak dipotong
            AspectRatio(
              aspectRatio: siap ? video.value.aspectRatio : 16 / 9,
              child: siap ? VideoPlayer(video) : null,
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Dibuat oleh',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70)),
                  const Text(
                    'Muhammad Irwansyah Abdillah',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 20),
                  kontak(Icons.chat_rounded, 'WhatsApp', '085122630874',
                      'https://wa.me/6285122630874'),
                  kontak(Icons.camera_alt_rounded, 'Instagram',
                      '@1rwansyah28', 'https://www.instagram.com/1rwansyah28'),
                  kontak(Icons.music_note_rounded, 'TikTok', '@irwwn_21',
                      'https://www.tiktok.com/@irwwn_21'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
