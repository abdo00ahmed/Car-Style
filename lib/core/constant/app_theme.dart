import 'package:flutter/material.dart';

class AppThemeDark {
  static bool isLight = false;

  static Color get primaryColor =>
      isLight ? const Color(0xFFF8F4EC) : const Color(0xFF16171B);

  static Color get secondaryColor =>
      isLight ? const Color(0xFFFFFFFF) : const Color(0xFF1E2026);

  static Color get focusAndButtonColor => const Color(0xFFF36D36);

  static Color get textColor =>
      isLight ? const Color(0xFF16171B) : const Color(0xFFFFFFFF);

  static Color get redColor =>
      isLight ? const Color(0xFFFF0000) : const Color(0xFFFF0000);

  static Color get greenColor => const Color(0xFF27AE60);

  static Color get blueColor =>
      isLight ? const Color(0xFF0000FF) : const Color(0xFF0000FF);

  static Color get itemColor =>
      isLight ? const Color(0xFFFFFFFF) : const Color(0xFF1E2026);

  /// النسخة التانية من الألوان
  static Color get primaryColor2 =>
      isLight ? const Color(0xFF16171B) : const Color(0xFFF8F4EC);

  static Color get secondaryColor2 =>
      isLight ? const Color(0xFFFFFFFF) : const Color(0xFF1E2026);

  static Color get focusAndButtonColor2 => const Color(0xFFF36D36);

  static Color get textColor2 =>
      isLight ? const Color(0xFFFFFFFF) : const Color(0xFF16171B);

  static Color get redColor2 => const Color(0xFFFF0000);

  static Color get greenColor2 => const Color(0xFF27AE60);

  static Color get blueColor2 => const Color(0xFF0000FF);

  static Color get itemColor2 => const Color(0xFFFFFFFF);

  static Color get pink => const Color(0xFFF36D36);
}
