import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Gambar latar template dari assets/tpl.
Future<pw.ImageProvider> muatLatar(String nama) async {
  final data = await rootBundle.load('assets/tpl/$nama.jpg');
  return pw.MemoryImage(data.buffer.asUint8List());
}

/// Huruf untuk desain. Diunduh sekali lewat internet, ada cadangan offline.
class Huruf {
  const Huruf(this.biasa, this.tebal, this.tegas, this.indah);
  final pw.Font biasa;
  final pw.Font tebal;
  final pw.Font tegas;
  final pw.Font indah;
}

Future<Huruf> muatHuruf() async {
  const batas = Duration(seconds: 8);
  try {
    return Huruf(
      await PdfGoogleFonts.poppinsRegular().timeout(batas),
      await PdfGoogleFonts.poppinsSemiBold().timeout(batas),
      await PdfGoogleFonts.poppinsBold().timeout(batas),
      await PdfGoogleFonts.greatVibesRegular().timeout(batas),
    );
  } catch (_) {
    return Huruf(
      pw.Font.helvetica(),
      pw.Font.helveticaBold(),
      pw.Font.helveticaBold(),
      pw.Font.timesItalic(),
    );
  }
}

/// Halaman penuh dengan gambar latar.
pw.Widget latarPenuh(pw.ImageProvider gambar) => pw.FullPage(
      ignoreMargins: true,
      child: pw.Image(gambar, fit: pw.BoxFit.fill),
    );

/// Deretan contoh template yang bisa digeser.
class PilihTemplate extends StatelessWidget {
  const PilihTemplate({
    super.key,
    required this.daftar,
    required this.dipilih,
    required this.ubah,
    this.tinggi = 90,
  });

  /// (nama file di assets/tpl, label)
  final List<(String, String)> daftar;
  final int dipilih;
  final ValueChanged<int> ubah;
  final double tinggi;

  @override
  Widget build(BuildContext context) {
    final warna = Theme.of(context).colorScheme.primary;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < daftar.length; i++)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: () => ubah(i),
                onLongPress: () => showDialog<void>(
                  context: context,
                  builder: (dialog) => Dialog(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(dialog),
                      child: InteractiveViewer(
                        child:
                            Image.asset('assets/tpl/${daftar[i].$1}.jpg'),
                      ),
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          width: 2.5,
                          color: dipilih == i ? warna : Colors.transparent,
                        ),
                      ),
                      child: Image.asset(
                        'assets/tpl/${daftar[i].$1}.jpg',
                        height: tinggi,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(daftar[i].$2),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Tinggi logo di PDF menurut pilihan Kecil, Sedang, atau Besar.
double tinggiLogo(SharedPreferences p, List<double> pilihan) =>
    pilihan[(p.getInt('ukuranLogo') ?? 1).clamp(0, 2)];

class PilihUkuranLogo extends StatefulWidget {
  const PilihUkuranLogo({super.key, required this.prefs});
  final SharedPreferences prefs;

  @override
  State<PilihUkuranLogo> createState() => _PilihUkuranLogoState();
}

class _PilihUkuranLogoState extends State<PilihUkuranLogo> {
  @override
  Widget build(BuildContext context) {
    final pilih = widget.prefs.getInt('ukuranLogo') ?? 1;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Wrap(
        spacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('Ukuran logo:'),
          for (final (i, n) in ['Kecil', 'Sedang', 'Besar'].indexed)
            ChoiceChip(
              label: Text(n),
              selected: pilih == i,
              onSelected: (_) async {
                await widget.prefs.setInt('ukuranLogo', i);
                if (mounted) setState(() {});
              },
            ),
        ],
      ),
    );
  }
}
