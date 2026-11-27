import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';

class SelectedVehicleBanner extends StatelessWidget {
  final String vehicle;

  const SelectedVehicleBanner({super.key, required this.vehicle});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppThemeDark.focusAndButtonColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.directions_car,
            color: AppThemeDark.focusAndButtonColor,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${context.tr('nav_vehicle')}: $vehicle',
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
