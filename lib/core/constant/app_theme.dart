import 'package:flutter/material.dart';

class AppThemeDark {
  static bool isLight = false;

  static Color get primaryColor =>
      isLight ? const Color(0xFFFFFFFF) : const Color(0xFF010116);

  static Color get secondaryColor =>
      isLight ? const Color(0xFF17132B) : const Color(0xFF17132B);

  static Color get focusAndButtonColor =>
      isLight ? const Color(0xFF3561FF) : const Color(0xFF3561FF);

  static Color get textColor =>
      isLight ? const Color(0xFF000000) : const Color(0xFFFFFFFF);

  static Color get redColor =>
      isLight ? const Color(0xFFFF0000) : const Color(0xFFFF0000);

  static Color get greenColor =>
      isLight ? const Color(0xFF1B6936) : const Color(0xFF1B6936);

  static Color get blueColor =>
      isLight ? const Color(0xFF0000FF) : const Color(0xFF0000FF);

  static Color get itemColor =>
      isLight ? const Color(0xFFD1D2D5) : const Color(0xFF17132B);

  /// النسخة التانية من الألوان
  static Color get primaryColor2 =>
      isLight ? const Color(0xFF010116) : const Color(0xFFFFFFFF);

  static Color get secondaryColor2 =>
      isLight ? const Color(0xFFFFFFFF) : const Color(0xFF17132B);

  static Color get focusAndButtonColor2 => const Color(0xFF3561FF);

  static Color get textColor2 =>
      isLight ? const Color(0xFFFFFFFF) : const Color(0xFF000000);

  static Color get redColor2 => const Color(0xFFFF0000);

  static Color get greenColor2 => const Color(0xFF1B6936);

  static Color get blueColor2 => const Color(0xFF0000FF);

  static Color get itemColor2 => const Color(0xFFD1D2D5);

  static Color get pink =>
      isLight ? const Color(0xFF3561FF) : const Color(0xFFE84D8A);
}
