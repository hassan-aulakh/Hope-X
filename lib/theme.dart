import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const kBg      = Color(0xFF07070B);
const kCard    = Color(0xFF101016);
const kCard2   = Color(0xFF15151D);
const kRed     = Color(0xFFFF1744);
const kRed2    = Color(0xFFB8002D);
const kGreen   = Color(0xFF00E676);
const kPurple  = Color(0xFF7C4DFF);
const kMuted   = Color(0xFF8D8D9E);
const kBorder  = Color(0x14FFFFFF);

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: kBg,
    fontFamily: GoogleFonts.inter().fontFamily,
  );
  return base.copyWith(
    colorScheme: const ColorScheme.dark(
      primary: kRed, secondary: kGreen, surface: kCard,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent, elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: kRed),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xFF0C0C12),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      hintStyle: const TextStyle(color: Color(0xFF4C4C59), fontSize: 13),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: kRed, width: 1.4),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: kRed,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: bold(13),
      ),
    ),
  );
}

TextStyle bold(double size, {Color? color, double weight = 800, double? spacing}) =>
    GoogleFonts.spaceGrotesk(
      fontSize: size,
      fontWeight: FontWeight.values[(weight ~/ 100).clamp(1, 9) - 1],
      color: color ?? Colors.white,
      letterSpacing: spacing ?? -0.3,
    );

TextStyle mono(double size, {Color? color, FontWeight w = FontWeight.w500}) =>
    GoogleFonts.jetBrainsMono(fontSize: size, color: color ?? Colors.white, fontWeight: w);
