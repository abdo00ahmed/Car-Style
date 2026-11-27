import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';

class RoadsideRequestCard extends StatelessWidget {
  const RoadsideRequestCard({
    super.key,
    required this.vehicle,
    required this.problem,
    required this.location,
    required this.status,
    required this.price,
    this.requestNumber,
    this.onTap,
  });

  final String vehicle;
  final String problem;
  final String location;
  final String status;
  final String price;
  final String? requestNumber;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final textColor = AppThemeDark.textColor;
    final muted = textColor.withValues(alpha: 0.58);
    final accent = AppThemeDark.focusAndButtonColor;

    return Material(
      color: AppThemeDark.itemColor,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: textColor.withValues(alpha: 0.08)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      requestNumber ?? vehicle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: TextStyle(
                        color: accent,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _RequestDetailRow(
                icon: Icons.directions_car_rounded,
                label: vehicle,
                color: muted,
              ),
              const SizedBox(height: 8),
              _RequestDetailRow(
                icon: Icons.build_circle_outlined,
                label: problem,
                color: muted,
              ),
              const SizedBox(height: 8),
              _RequestDetailRow(
                icon: Icons.location_on_outlined,
                label: location,
                color: muted,
              ),
              const SizedBox(height: 14),
              Divider(height: 1, color: textColor.withValues(alpha: 0.08)),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isArabic(context) ? 'السعر التقديري' : 'Estimated price',
                    style: TextStyle(color: muted, fontSize: 12),
                  ),
                  Text(
                    price,
                    style: TextStyle(
                      color: accent,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RequestDetailRow extends StatelessWidget {
  const _RequestDetailRow({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppThemeDark.focusAndButtonColor),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontSize: 12),
          ),
        ),
      ],
    );
  }
}

bool _isArabic(BuildContext context) =>
    Directionality.of(context) == TextDirection.rtl;
