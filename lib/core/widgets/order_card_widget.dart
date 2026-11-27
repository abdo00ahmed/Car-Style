import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';

class OrderCardWidget extends StatelessWidget {
  final String orderId;
  final String serviceName;
  final String status;
  final String assignedTo;
  final double price;
  final VoidCallback? onTap;
  final Widget? bottomWidget;

  const OrderCardWidget({
    Key? key,
    required this.orderId,
    required this.serviceName,
    required this.status,
    required this.assignedTo,
    required this.price,
    this.onTap,
    this.bottomWidget,
  }) : super(key: key);

  Color _getStatusColor() {
    if (status.toLowerCase() == 'completed') {
      return AppThemeDark.greenColor;
    } else if (status.toLowerCase() == 'pending') {
      return const Color(0xFFC48B47); // Brown/orange color from screenshot
    }
    return AppThemeDark.focusAndButtonColor;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: AppThemeDark.itemColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '#${orderId.toUpperCase()}',
                              style: TextStyle(
                                color: AppThemeDark.textColor.withOpacity(0.5),
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.2,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              serviceName,
                              style: TextStyle(
                                color: AppThemeDark.textColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Transform.rotate(
                        angle: -0.1, // Slight rotation for the stamp effect
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(color: _getStatusColor(), width: 1.5),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            status.toLowerCase(),
                            style: TextStyle(
                              color: _getStatusColor(),
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Custom Dashed Divider
                  SizedBox(
                    height: 1,
                    width: double.infinity,
                    child: CustomPaint(
                      painter: _DashedLinePainter(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          assignedTo,
                          style: TextStyle(
                            color: AppThemeDark.textColor.withOpacity(0.6),
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '\$${price.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: AppThemeDark.textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (bottomWidget != null) ...[
                    const SizedBox(height: 16),
                    bottomWidget!,
                  ],
                ],
              ),
            ),
            // Left Cutout
            Positioned(
              left: -10,
              top: 75,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppThemeDark.primaryColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            // Right Cutout
            Positioned(
              right: -10,
              top: 75,
              child: Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: AppThemeDark.primaryColor,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 5;
    double dashSpace = 4;
    double startX = 0;
    
    final paint = Paint()
      ..color = AppThemeDark.textColor.withOpacity(0.2)
      ..strokeWidth = 1;

    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
