import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTextStyles {
  AppTextStyles._();

  // Nunito 700 — headings & display names
  static TextStyle displayLarge(Color color) =>
      GoogleFonts.nunito(fontSize: 28, fontWeight: FontWeight.w700, color: color);

  static TextStyle displayMedium(Color color) =>
      GoogleFonts.nunito(fontSize: 22, fontWeight: FontWeight.w700, color: color);

  static TextStyle titleLarge(Color color) =>
      GoogleFonts.nunito(fontSize: 18, fontWeight: FontWeight.w700, color: color);

  static TextStyle username(Color color) =>
      GoogleFonts.nunito(fontSize: 15, fontWeight: FontWeight.w700, color: color);

  // Inter — body & UI
  static TextStyle bodyLarge(Color color) =>
      GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w400, color: color);

  static TextStyle bodyMedium(Color color) =>
      GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w400, color: color);

  static TextStyle bodySmall(Color color) =>
      GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w400, color: color);

  static TextStyle labelLarge(Color color) =>
      GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500, color: color);

  static TextStyle labelMedium(Color color) =>
      GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w500, color: color);

  static TextStyle labelSmall(Color color) =>
      GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500, color: color);

  static TextStyle caption(Color color) =>
      GoogleFonts.inter(fontSize: 11, fontWeight: FontWeight.w400, color: color);
}
