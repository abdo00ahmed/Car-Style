import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/helpers/extensions.dart';

class AppFonts {
  static TextStyle splashTitle(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(32),
    fontWeight: FontWeight.bold,
    color: AppThemeDark.textColor,
  );

  static TextStyle screenTitle(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(24),
    fontWeight: FontWeight.bold,
    color: AppThemeDark.textColor,
  );

  static TextStyle sectionTitle(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(20),
    fontWeight: FontWeight.w600,
    color: AppThemeDark.textColor,
  );

  static TextStyle cardTitle(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(18),
    fontWeight: FontWeight.w600,
    color: AppThemeDark.textColor,
  );

  static TextStyle cardSubtitle(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(14),
    fontWeight: FontWeight.w400,
    color: AppThemeDark.textColor,
  );

  static TextStyle buttonText(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(16),
    fontWeight: FontWeight.w600,
    color: AppThemeDark.textColor,
  );

  static TextStyle inputText(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(16),
    fontWeight: FontWeight.w400,
    color: AppThemeDark.textColor,
  );

  static TextStyle hintText(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(14),
    fontWeight: FontWeight.w400,
    color: AppThemeDark.textColor,
  );

  static TextStyle labelText(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(14),
    fontWeight: FontWeight.w500,
    color: AppThemeDark.textColor,
  );

  static TextStyle bodyText(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(16),
    fontWeight: FontWeight.w400,
    color: AppThemeDark.textColor,
  );

  static TextStyle bodySmall(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(14),
    fontWeight: FontWeight.w400,
    color: AppThemeDark.textColor,
  );

  static TextStyle priceText(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(18),
    fontWeight: FontWeight.bold,
    color: AppThemeDark.textColor,
  );

  static TextStyle captionText(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(12),
    fontWeight: FontWeight.w400,
    color: AppThemeDark.textColor,
  );

  static TextStyle errorText(BuildContext context) => TextStyle(
    fontSize: context.calcFonts(12),
    fontWeight: FontWeight.w500,
    color: AppThemeDark.textColor,
  );
}
