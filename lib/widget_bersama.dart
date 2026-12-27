import 'package:flutter/material.dart';

class LogoPengguna extends StatelessWidget {
  const LogoPengguna(this.logo, {super.key, this.ukuran = 48});
  final String logo;
  final double ukuran;

  @override
  Widget build(BuildContext context) {
    if (logo == 'brand') {
      return Image.asset('assets/logo.png', width: ukuran, height: ukuran);
    }
    return SizedBox.square(
      dimension: ukuran,
      child: FittedBox(child: Text(logo)),
    );
  }
}
