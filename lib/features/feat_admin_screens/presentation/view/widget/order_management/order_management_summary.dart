import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';

class OrderManagementSummary extends StatelessWidget {
  const OrderManagementSummary({
    required this.totalRevenue,
    required this.paidRevenue,
    super.key,
  });

  final double totalRevenue;
  final double paidRevenue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppThemeDark.textColor.withOpacity(0.06)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('total_revenue'),
                  style: TextStyle(
                    color: AppThemeDark.textColor.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${totalRevenue.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 1,
            height: 40,
            color: AppThemeDark.textColor.withOpacity(0.1),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('paid')} Online',
                  style: TextStyle(
                    color: AppThemeDark.greenColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '\$${paidRevenue.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppThemeDark.greenColor,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
