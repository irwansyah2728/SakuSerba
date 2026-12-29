import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'laporan.dart';
import 'setelan.dart';
import 'splash.dart';
import 'tema.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  Laporan.pasang(prefs);
  runApp(MyApp(setelan: Setelan(prefs)));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.setelan});
  final Setelan setelan;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: setelan,
      builder: (context, _) => MaterialApp(
        title: 'SakuSerba',
        debugShowCheckedModeBanner: false,
        theme: buatTema(setelan.warna, Brightness.light),
        darkTheme: buatTema(setelan.warna, Brightness.dark),
        themeMode: setelan.gelap ? ThemeMode.dark : ThemeMode.light,
        home: Splash(setelan: setelan),
      ),
    );
  }
}
