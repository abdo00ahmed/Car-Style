import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_states.dart';

class CartOrderSummary extends StatelessWidget {
  final CartState state;
  final VoidCallback onCheckout;

  const CartOrderSummary({
    super.key,
    required this.state,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${context.tr('subtotal')} (${state.totalItemsCount} ${state.totalItemsCount == 1 ? context.tr('item') : context.tr('items')})',
                  style: TextStyle(
                    color: AppThemeDark.textColor.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                Text(
                  '\$${state.subtotal.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('delivery_fee'),
                  style: TextStyle(
                    color: AppThemeDark.textColor.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                Text(
                  state.deliveryFee == 0.0
                      ? context.tr('free')
                      : '\$${state.deliveryFee.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: state.deliveryFee == 0.0
                        ? AppThemeDark.greenColor
                        : AppThemeDark.textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.tr('total'),
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '\$${state.grandTotal.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppThemeDark.focusAndButtonColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppThemeDark.focusAndButtonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 2,
                ),
                onPressed: onCheckout,
                child: Text(
                  context.tr('proceed_checkout'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
