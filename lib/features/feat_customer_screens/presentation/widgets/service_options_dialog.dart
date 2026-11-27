import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';

class ServiceOptionsDialog {
  static Future<void> show(
    BuildContext context, {
    required ServiceEntity service,
    required VoidCallback onAddToCart,
    required VoidCallback onBookNow,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppThemeDark.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Text(
          service.name,
          style: TextStyle(
            color: AppThemeDark.textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${context.tr('price')}: \$${service.price.toStringAsFixed(2)}',
              style: TextStyle(
                color: AppThemeDark.focusAndButtonColor,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (service.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                service.description,
                style: TextStyle(
                  color: AppThemeDark.textColor.withOpacity(0.7),
                  fontSize: 13,
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              context.tr('cancel'),
              style: TextStyle(color: AppThemeDark.textColor.withOpacity(0.6)),
            ),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: AppThemeDark.focusAndButtonColor),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              onAddToCart();
            },
            child: Text(
              context.tr('add_to_cart'),
              style: TextStyle(color: AppThemeDark.focusAndButtonColor),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemeDark.focusAndButtonColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () {
              Navigator.pop(dialogContext);
              onBookNow();
            },
            child: Text(
              context.tr('rebook'),
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
