import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kColorBackground = Color(0xFFFFF5EC);
const kColorSurface = Color(0xFFF0E8DF);
const kColorBorder = Color(0xFFE8D5C0);
const kColorPrimary = Color(0xFFE07A5F);
const kColorSecondary = Color(0xFF81B29A);
const kColorTextDark = Color(0xFF5C3D2E);
const kColorTextMid = Color(0xFFA07858);
const kColorTextLight = Color(0xFFC0A090);

const kPlayerColors = [
  Color(0xFFFFE0CC),
  Color(0xFFC8E6C9),
  Color(0xFFBBDEFB),
  Color(0xFFF8BBD9),
  Color(0xFFFFF9C4),
  Color(0xFFE1BEE7),
  Color(0xFFB2DFDB),
  Color(0xFFFFCCBC),
];

const kPlayerTextColors = [
  Color(0xFF7A4030),
  Color(0xFF2E5C35),
  Color(0xFF1A4A7A),
  Color(0xFF7A1A50),
  Color(0xFF7A6A00),
  Color(0xFF5A2A7A),
  Color(0xFF1A5A54),
  Color(0xFF7A3020),
];

ThemeData buildAppTheme() {
  return ThemeData(
    scaffoldBackgroundColor: kColorBackground,
    colorScheme: const ColorScheme.light(
      primary: kColorPrimary,
      secondary: kColorSecondary,
      surface: kColorBackground,
    ),
    textTheme: GoogleFonts.nunitoTextTheme().apply(
      bodyColor: kColorTextDark,
      displayColor: kColorTextDark,
    ),
    useMaterial3: true,
  );
}
