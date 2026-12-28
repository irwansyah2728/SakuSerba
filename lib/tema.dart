import 'package:flutter/material.dart';

const navy = Color(0xFF0B1B3F);
const royal = Color(0xFF2F55D4);
const emas = Color(0xFFE0B04A);

ThemeData buatTema(Color warna, Brightness terang) {
  final gelap = terang == Brightness.dark;
  final skema = ColorScheme.fromSeed(
    seedColor: warna,
    brightness: terang,
    dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
  ).copyWith(surface: gelap ? const Color(0xFF05070D) : const Color(0xFFF5F7FC));
  final kartu = gelap ? const Color(0xFF11141C) : Colors.white;
  return ThemeData(
    colorScheme: skema,
    fontFamily: 'PlusJakartaSans',
    scaffoldBackgroundColor: skema.surface,
    appBarTheme: AppBarTheme(
      backgroundColor: skema.surface,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: kartu,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: skema.outlineVariant.withValues(alpha: 0.4)),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(backgroundColor: kartu),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: kartu,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: skema.primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
    ),
  );
}
