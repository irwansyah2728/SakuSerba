import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../setelan.dart';
import '../update.dart';
import '../pengingat.dart';
import 'cadangan.dart';
import 'desain.dart';
import 'tanda_tangan.dart';
import 'tentang.dart';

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
    final p = await SharedPreferences.getInstance();
    if (!mounted) return;
    await cekUpdate(context, manual: true, prefs: p);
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

Future<void> _pilihGambar(Setelan setelan, String kunci, double lebar) async {
  final file = await ImagePicker()
      .pickImage(source: ImageSource.gallery, maxWidth: lebar);
  if (file == null) return;
  await setelan.prefs.setString(kunci, base64Encode(await file.readAsBytes()));
  setelan.muatUlang();
}

class _Profil extends StatefulWidget {
  const _Profil({required this.setelan});
  final Setelan setelan;

  @override
  State<_Profil> createState() => _ProfilState();
}

class _ProfilState extends State<_Profil> {
  late final nama = TextEditingController(
      text: widget.setelan.prefs.getString('profilNama') ?? '');

  @override
  void dispose() {
    nama.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final foto = widget.setelan.prefs.getString('profilFoto');
    return Column(
      children: [
        GestureDetector(
          onTap: () => _pilihGambar(widget.setelan, 'profilFoto', 400),
          child: CircleAvatar(
            radius: 48,
            backgroundImage:
                foto == null ? null : MemoryImage(base64Decode(foto)),
            child: foto == null
                ? const Icon(Icons.add_a_photo_rounded, size: 34)
                : null,
          ),
        ),
        const SizedBox(height: 8),
        const Text('Ketuk untuk ganti foto'),
        const SizedBox(height: 12),
        TextField(
          controller: nama,
          decoration: const InputDecoration(labelText: 'Nama panggilan'),
          onChanged: (v) {
            widget.setelan.prefs.setString('profilNama', v.trim());
          },
        ),
      ],
    );
  }
}

/// Logo dan tanda tangan yang dipakai di semua dokumen.
class _Dokumen extends StatelessWidget {
  const _Dokumen({required this.setelan});
  final Setelan setelan;

  Widget baris(String judul, String kunci, VoidCallback pilih) {
    final data = setelan.prefs.getString(kunci);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        width: 56,
        height: 56,
        color: Colors.white,
        child: data == null
            ? const Icon(Icons.add_rounded, color: Colors.black54)
            : Image.memory(base64Decode(data)),
      ),
      title: Text(judul),
      subtitle: Text(data == null ? 'Belum ada' : 'Tersimpan'),
      trailing: data == null
          ? null
          : IconButton(
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () async {
                await setelan.prefs.remove(kunci);
                setelan.muatUlang();
              },
            ),
      onTap: pilih,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        baris('Logo saya', 'logoSaya',
            () => _pilihGambar(setelan, 'logoSaya', 600)),
        baris('Tanda tangan saya', 'ttdSaya', () async {
          final data = await Navigator.push<Uint8List>(
            context,
            MaterialPageRoute(builder: (_) => const TandaTangan()),
          );
          if (data == null) return;
          await setelan.prefs.setString('ttdSaya', base64Encode(data));
          setelan.muatUlang();
        }),
        const SizedBox(height: 8),
        PilihUkuranLogo(prefs: setelan.prefs),
      ],
    );
  }
}

class _Alarm extends StatelessWidget {
  const _Alarm({required this.setelan});
  final Setelan setelan;

  Future<void> terapkan() async {
    setelan.muatUlang();
    await Pengingat.sinkron(setelan.prefs);
  }

  @override
  Widget build(BuildContext context) {
    final p = setelan.prefs;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Bunyi sampai dimatikan'),
          value: Pengingat.pakaiAlarm(p),
          onChanged: (v) async {
            await p.setBool('pakaiAlarm', v);
            await terapkan();
          },
        ),
        Wrap(
          spacing: 8,
          children: [
            for (var i = 0; i < Pengingat.suara.length; i++)
              ChoiceChip(
                label: Text(Pengingat.suara[i].$1),
                selected: Pengingat.indeksSuara(p) == i,
                onSelected: (_) async {
                  await p.setInt('suaraAlarm', i);
                  await terapkan();
                },
              ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () async {
            final pesan = ScaffoldMessenger.of(context);
            final berhasil = await Pengingat.tes(p);
            pesan.showSnackBar(SnackBar(
              duration: const Duration(seconds: 20),
              content: Text(berhasil
                  ? 'Alarm tes berbunyi'
                  : 'Alarm gagal. Cek izin notifikasi.'),
              action: berhasil
                  ? const SnackBarAction(
                      label: 'Matikan', onPressed: Pengingat.hentikanTes)
                  : null,
            ));
          },
          icon: const Icon(Icons.alarm_on_rounded),
          label: const Text('Tes alarm'),
        ),
      ],
    );
  }
}

Widget _tautan(IconData ikon, String judul, String info, String alamat) {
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

Widget _kartu(List<Widget> isi) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: isi,
          ),
        ),
      ),
    );

Widget _label(String teks) => Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(teks, style: const TextStyle(fontWeight: FontWeight.w800)),
    );

class Pengaturan extends StatelessWidget {
  const Pengaturan({super.key, required this.setelan});
  final Setelan setelan;

  void buka(BuildContext context, String judul, List<Widget> Function() isi) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ListenableBuilder(
          listenable: setelan,
          builder: (_, __) => Scaffold(
            appBar: AppBar(title: Text(judul)),
            body: ListView(
              padding: const EdgeInsets.all(20),
              children: isi(),
            ),
          ),
        ),
      ),
    );
  }

  Widget menu(IconData ikon, Color warna, String judul, String info,
      VoidCallback ketuk,
      {bool titik = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Card(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          leading: Badge(
            isLabelVisible: titik,
            smallSize: 10,
            child: CircleAvatar(
              backgroundColor: warna,
              child: Icon(ikon, color: Colors.white),
            ),
          ),
          title: Text(judul,
              style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Text(info),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: ketuk,
        ),
      ),
    );
  }

  List<Widget> isiBagikan(BuildContext context) => [
        _kartu([
          _tautan(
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
      ];

  List<Widget> isiTampilan() => [
        _kartu([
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
                        ? const Icon(Icons.check_rounded, color: Colors.white)
                        : null,
                  ),
                ),
            ],
          ),
        ]),
      ];

  List<Widget> isiBackup() => [
        _kartu([
          Cadangan(setelan: setelan),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Ingatkan backup tiap minggu'),
            value: setelan.prefs.getBool('ingatBackup') ?? true,
            onChanged: (v) async {
              await setelan.prefs.setBool('ingatBackup', v);
              setelan.muatUlang();
            },
          ),
        ]),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          menu(Icons.lock_rounded, const Color(0xFF2F55D4), 'Kunci aplikasi',
              'Pasang atau matikan PIN', () {
            buka(context, 'Kunci aplikasi', () => [
                  _kartu([_AturPin(setelan: setelan)]),
                ]);
          }),
          menu(Icons.person_rounded, const Color(0xFF6B3FD6),
              'Tentang pembuat', 'Kontak dan media sosial', () {
            Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => Tentang(setelan: setelan)),
            );
          }),
          menu(Icons.share_rounded, const Color(0xFF0E8C6A),
              'Bagikan aplikasi', 'WhatsApp atau salin link', () {
            buka(context, 'Bagikan aplikasi', () => isiBagikan(context));
          }),
          menu(Icons.badge_rounded, const Color(0xFFE8771E),
              'Profil & dokumen', 'Foto, nama, logo, tanda tangan', () {
            buka(context, 'Profil & dokumen', () => [
                  _label('Profil'),
                  _kartu([_Profil(setelan: setelan)]),
                  _label('Logo & tanda tangan'),
                  _kartu([_Dokumen(setelan: setelan)]),
                ]);
          }),
          menu(Icons.palette_rounded, const Color(0xFFD42F5B), 'Tampilan',
              'Mode gelap dan warna tema', () {
            buka(context, 'Tampilan', isiTampilan);
          }),
          menu(Icons.alarm_rounded, const Color(0xFFC98A00), 'Alarm',
              'Suara dan tes alarm', () {
            buka(context, 'Alarm', () => [
                  _kartu([_Alarm(setelan: setelan)]),
                ]);
          }),
          menu(Icons.backup_rounded, const Color(0xFF11799A), 'Backup data',
              'Simpan dan pulihkan', () {
            buka(context, 'Backup data', isiBackup);
          }),
          menu(Icons.feedback_rounded, const Color(0xFF55617A),
              'Saran & lapor error', 'Kirim lewat WhatsApp', () {
            buka(context, 'Saran & lapor error', () => [
                  _kartu([
                    _tautan(
                      Icons.chat_rounded,
                      'Kirim lewat WhatsApp',
                      'Ceritakan saran atau masalahnya',
                      'https://wa.me/6285122630874?text=${Uri.encodeComponent('Saran/laporan SakuSerba: ')}',
                    ),
                  ]),
                ]);
          }),
          ValueListenableBuilder<bool>(
            valueListenable: adaUpdate,
            builder: (_, ada, __) => menu(
              Icons.system_update_rounded,
              const Color(0xFF1537EB),
              'Versi & update',
              ada ? 'Ada versi baru' : 'Cek versi terbaru',
              () => buka(context, 'Versi & update', () => [
                    _kartu(const [_InfoVersi()]),
                  ]),
              titik: ada,
            ),
          ),
        ],
      ),
    );
  }
}
