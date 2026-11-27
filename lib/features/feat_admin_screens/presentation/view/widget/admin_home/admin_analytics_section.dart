import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';

class AdminAnalyticsSection extends StatelessWidget {
  final List<int> monthlyRevenue;

  const AdminAnalyticsSection({super.key, required this.monthlyRevenue});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sales Analytics',
          style: TextStyle(
            color: AppThemeDark.textColor,
            fontSize: context.fontMedium,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: context.paddingSmall),
        Container(
          padding: EdgeInsets.all(context.paddingMedium),
          decoration: BoxDecoration(
            color: AppThemeDark.itemColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(
              monthlyRevenue.length,
              (index) {
                final value = monthlyRevenue[index];
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        Container(
                          height: value.toDouble() * 0.9,
                          decoration: BoxDecoration(
                            color: index.isEven
                                ? AppThemeDark.pink
                                : AppThemeDark.focusAndButtonColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${index + 1}',
                          style: TextStyle(
                            color: AppThemeDark.textColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        SizedBox(height: context.paddingMedium),
        Container(
          width: double.infinity,
          padding: EdgeInsets.all(context.paddingMedium),
          decoration: BoxDecoration(
            color: AppThemeDark.itemColor,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Weekly Performance',
                style: TextStyle(
                  color: AppThemeDark.textColor,
                  fontSize: context.fontSmall,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: context.paddingSmall),
              ...[
                'Customer retention',
                'Service completion',
                'Ticket resolution',
              ].map(
                (label) => Padding(
                  padding: EdgeInsets.symmetric(
                    vertical: context.paddingSmall / 2,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: TextStyle(
                            color: AppThemeDark.textColor,
                            fontSize: context.fontSmall,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 120,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: label == 'Customer retention'
                                ? 0.8
                                : label == 'Service completion'
                                ? 0.72
                                : 0.68,
                            minHeight: 8,
                            backgroundColor: AppThemeDark.primaryColor,
                            color: label == 'Customer retention'
                                ? AppThemeDark.greenColor
                                : label == 'Service completion'
                                ? AppThemeDark.focusAndButtonColor
                                : AppThemeDark.pink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
