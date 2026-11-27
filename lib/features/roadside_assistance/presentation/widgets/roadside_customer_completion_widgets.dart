import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';

class RoadsidePriceBreakdownCard extends StatelessWidget {
  const RoadsidePriceBreakdownCard({
    super.key,
    required this.problem,
    required this.amountLabel,
  });

  final String problem;
  final String amountLabel;

  @override
  Widget build(BuildContext context) {
    final muted = AppThemeDark.textColor.withValues(alpha: 0.6);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(problem)),
              Text(
                amountLabel,
                textAlign: TextAlign.end,
                style: TextStyle(color: muted, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: muted.withValues(alpha: 0.2)),
          const SizedBox(height: 8),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Total',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                amountLabel,
                textAlign: TextAlign.end,
                style: TextStyle(
                  color: AppThemeDark.focusAndButtonColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class RoadsideInfoBanner extends StatelessWidget {
  const RoadsideInfoBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppThemeDark.greenColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(message, style: TextStyle(color: AppThemeDark.greenColor)),
    );
  }
}

class RoadsideCompletionIllustration extends StatelessWidget {
  const RoadsideCompletionIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppThemeDark.greenColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(
        Icons.check_circle_outline_rounded,
        color: AppThemeDark.greenColor,
        size: 56,
      ),
    );
  }
}
