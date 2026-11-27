import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';

class RoadsideMapPreview extends StatelessWidget {
  const RoadsideMapPreview({super.key, this.height = 220, this.label});

  final double height;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final textColor = AppThemeDark.textColor;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _MapPreviewPainter(
                  backgroundColor: AppThemeDark.itemColor,
                  roadColor: textColor.withValues(alpha: 0.06),
                  accentColor: AppThemeDark.focusAndButtonColor,
                ),
              ),
            ),
            PositionedDirectional(
              start: 14,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppThemeDark.primaryColor.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: textColor.withValues(alpha: 0.08)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.map_outlined,
                      size: 15,
                      color: AppThemeDark.focusAndButtonColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      label ??
                          (_isArabic(context)
                              ? 'معاينة الخريطة'
                              : 'Map preview'),
                      style: TextStyle(
                        color: textColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPreviewPainter extends CustomPainter {
  const _MapPreviewPainter({
    required this.backgroundColor,
    required this.roadColor,
    required this.accentColor,
  });

  final Color backgroundColor;
  final Color roadColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawColor(backgroundColor, BlendMode.src);

    final roadPaint = Paint()
      ..color = roadColor
      ..strokeWidth = 18
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final paths = [
      Path()
        ..moveTo(size.width * 0.05, size.height * 0.25)
        ..cubicTo(
          size.width * 0.35,
          size.height * 0.12,
          size.width * 0.48,
          size.height * 0.48,
          size.width * 0.96,
          size.height * 0.2,
        ),
      Path()
        ..moveTo(size.width * 0.14, size.height * 1.08)
        ..cubicTo(
          size.width * 0.24,
          size.height * 0.55,
          size.width * 0.56,
          size.height * 0.6,
          size.width * 0.7,
          -size.height * 0.08,
        ),
      Path()
        ..moveTo(size.width * 0.54, size.height * 1.05)
        ..cubicTo(
          size.width * 0.52,
          size.height * 0.72,
          size.width * 0.78,
          size.height * 0.62,
          size.width * 1.08,
          size.height * 0.78,
        ),
    ];

    for (final path in paths) {
      canvas.drawPath(path, roadPaint);
    }

    final marker = Offset(size.width * 0.69, size.height * 0.57);
    canvas.drawCircle(
      marker,
      18,
      Paint()..color = accentColor.withValues(alpha: 0.16),
    );
    canvas.drawCircle(marker, 8, Paint()..color = accentColor);
    canvas.drawCircle(marker, 3, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _MapPreviewPainter oldDelegate) =>
      backgroundColor != oldDelegate.backgroundColor ||
      roadColor != oldDelegate.roadColor ||
      accentColor != oldDelegate.accentColor;
}

bool _isArabic(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl;
