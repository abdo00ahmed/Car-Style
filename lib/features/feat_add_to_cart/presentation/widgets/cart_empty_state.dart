import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';

class CartEmptyState extends StatelessWidget {
  final VoidCallback onBrowseServices;

  const CartEmptyState({super.key, required this.onBrowseServices});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: AppThemeDark.itemColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.remove_shopping_cart_outlined,
                size: 72,
                color: AppThemeDark.focusAndButtonColor,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              context.tr('cart_empty_title'),
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('cart_empty_subtitle'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppThemeDark.textColor.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppThemeDark.focusAndButtonColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              onPressed: onBrowseServices,
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              label: Text(
                context.tr('browse_services'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
