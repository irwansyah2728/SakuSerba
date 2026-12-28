import 'package:flutter/material.dart';
import '../setelan.dart';
import 'catatan.dart';
import 'foto_pdf.dart';
import 'habit.dart';
import 'keuangan.dart';
import 'patungan.dart';
import 'qr.dart';
import 'sertifikat.dart';
import 'skor.dart';
import 'spin.dart';
import 'tod.dart';
import 'tugas.dart';

class Fitur {
  const Fitur(this.judul, this.info, this.ikon, this.halaman);
  final String judul;
  final String info;
  final IconData ikon;
  final Widget Function(Setelan) halaman;
}

final daftarFitur = <String, Fitur>{
  'sertifikat': Fitur(
    'Sertifikat',
    'Buat PDF massal',
    Icons.workspace_premium_rounded,
    (_) => const Sertifikat(),
  ),
  'catatan': Fitur(
    'Catatan',
    'Simpan ide dan tugas',
    Icons.sticky_note_2_rounded,
    (s) => Catatan(prefs: s.prefs),
  ),
  'spin': Fitur(
    'Spin Makan',
    'Bingung? Putar saja',
    Icons.casino_rounded,
    (_) => const SpinMakan(),
  ),
  'patungan': Fitur(
    'Patungan',
    'Bagi tagihan rata',
    Icons.groups_rounded,
    (_) => const Patungan(),
  ),
  'skor': Fitur(
    'Papan Skor',
    'Badminton, domino, kartu',
    Icons.scoreboard_rounded,
    (_) => const PapanSkor(),
  ),
  'tod': Fitur(
    'Truth or Dare',
    'Seru buat nongkrong',
    Icons.celebration_rounded,
    (_) => const TruthOrDare(),
  ),
  'keuangan': Fitur(
    'Keuangan',
    'Saldo dan grafik',
    Icons.account_balance_wallet_rounded,
    (s) => Keuangan(prefs: s.prefs),
  ),
  'tugas': Fitur(
    'Tugas',
    'Daftar dan tenggat',
    Icons.task_alt_rounded,
    (s) => Tugas(prefs: s.prefs),
  ),
  'habit': Fitur(
    'Habit',
    'Centang harian',
    Icons.local_fire_department_rounded,
    (s) => Habit(prefs: s.prefs),
  ),
  'qr': Fitur(
    'Kode QR',
    'Scan dan buat',
    Icons.qr_code_rounded,
    (_) => const KodeQr(),
  ),
  'fotopdf': Fitur(
    'Foto ke PDF',
    'Gabung banyak foto',
    Icons.picture_as_pdf_rounded,
    (_) => const FotoPdf(),
  ),
};

/// Mencegah halaman terbuka dua kali kalau diketuk cepat.
void bukaFitur(BuildContext context, Setelan setelan, String id) {
  if (ModalRoute.of(context)?.isCurrent != true) return;
  Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => daftarFitur[id]!.halaman(setelan),
    ),
  );
}
