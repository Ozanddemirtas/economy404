import 'package:flutter/material.dart';

abstract final class Palette {
  static const sun = Color(0xFFFFD452);
  static const plum = Color(0xFF35193F);
  static const coral = Color(0xFFFF5A78);
  static const mint = Color(0xFF12A37B);
  static const cream = Color(0xFFFFF5D1);
  static const mute = Color(0xFF735C7A);
  static const alert = Color(0xFFC42446);
  static const pink = Color(0xFFFF9BAC);
  static const paleMint = Color(0xFF8FDCC3);
  static const track = Color(0x1F35193F);
}

/// Yazı tipleri değişken ağırlıklı olduğu için eksen de ayrıca verilir.
TextStyle _font(String family, double size, int weight, Color color) => TextStyle(
  fontFamily: family,
  fontSize: size,
  color: color,
  fontWeight: FontWeight.values[weight ~/ 100 - 1],
  fontVariations: [FontVariation('wght', weight.toDouble())],
);

TextStyle display(double size, [Color color = Palette.plum]) =>
    _font('Baloo2', size, 800, color).copyWith(height: 1.1);

TextStyle body(double size, [int weight = 700, Color color = Palette.plum]) =>
    _font('Nunito', size, weight, color);

final appTheme = ThemeData(
  fontFamily: 'Nunito',
  scaffoldBackgroundColor: Palette.cream,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Palette.coral,
    primary: Palette.plum,
    surface: Palette.cream,
    onSurface: Palette.plum,
  ),
  textTheme: TextTheme(bodyMedium: body(16, 500), bodyLarge: body(17, 700)),
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: Palette.plum,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(54),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      textStyle: body(17, 800, Colors.white),
    ),
  ),
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: Palette.mute,
      minimumSize: const Size(44, 44),
      textStyle: body(15, 800),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: const BorderSide(color: Palette.plum, width: 2.5),
    ),
  ),
);
