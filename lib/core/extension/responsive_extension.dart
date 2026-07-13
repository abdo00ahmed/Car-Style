import 'package:flutter/material.dart';

extension ResponsiveExtension on BuildContext {
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;

  double get paddingSmall => screenWidth * 0.04;
  double get paddingMedium => screenWidth * 0.06;
  double get paddingLarge => screenWidth * 0.08;

  double get fontSmall => screenWidth * 0.035;
  double get fontMedium => screenWidth * 0.045;
  double get fontLarge => screenWidth * 0.06;

  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600 && screenWidth < 1024;
  bool get isDesktop => screenWidth >= 1024;
}
