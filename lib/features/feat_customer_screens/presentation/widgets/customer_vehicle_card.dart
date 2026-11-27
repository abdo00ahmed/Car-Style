import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';

class CustomerVehicleCard extends StatelessWidget {
  final String? vehicleName;
  final VoidCallback onTap;

  const CustomerVehicleCard({
    super.key,
    required this.vehicleName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppThemeDark.itemColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppThemeDark.textColor.withOpacity(0.06),
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppThemeDark.primaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.directions_car_filled,
                color: AppThemeDark.focusAndButtonColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    vehicleName ?? context.tr('no_vehicle_selected'),
                    style: TextStyle(
                      color: AppThemeDark.textColor,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    vehicleName != null
                        ? '${context.tr('last_service')} • 18 ${context.tr('days_ago')}'
                        : context.tr('tap_to_select_vehicle'),
                    style: TextStyle(
                      color: AppThemeDark.textColor.withOpacity(0.6),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppThemeDark.textColor.withOpacity(0.5),
            ),
          ],
        ),
      ),
    );
  }
}
