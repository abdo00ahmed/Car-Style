import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';

class RoadsideWorkerWaitingCard extends StatelessWidget {
  const RoadsideWorkerWaitingCard({
    super.key,
    required this.isArabic,
    required this.onChat,
    required this.onCall,
  });

  final bool isArabic;
  final VoidCallback onChat;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppThemeDark.focusAndButtonColor.withValues(
              alpha: 0.15,
            ),
            child: Icon(
              Icons.engineering_rounded,
              color: AppThemeDark.focusAndButtonColor,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isArabic ? 'الفني' : 'Your worker',
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  isArabic ? 'بانتظار تعيين الفني' : 'Waiting for assignment',
                  style: TextStyle(
                    color: AppThemeDark.textColor.withValues(alpha: 0.58),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(onPressed: onChat, icon: const Icon(Icons.chat_outlined)),
          IconButton(onPressed: onCall, icon: const Icon(Icons.call_outlined)),
        ],
      ),
    );
  }
}

class RoadsideRequestSummaryCard extends StatelessWidget {
  const RoadsideRequestSummaryCard({
    super.key,
    required this.vehicle,
    required this.problem,
    required this.location,
    required this.notes,
    required this.isArabic,
  });

  final String vehicle;
  final String problem;
  final String location;
  final String notes;
  final bool isArabic;

  @override
  Widget build(BuildContext context) {
    final muted = AppThemeDark.textColor.withValues(alpha: 0.62);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isArabic ? 'ملخص الطلب' : 'Request summary',
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          RoadsideSummaryLine(
            icon: Icons.directions_car_outlined,
            text: vehicle,
          ),
          RoadsideSummaryLine(icon: Icons.build_outlined, text: problem),
          RoadsideSummaryLine(icon: Icons.location_on_outlined, text: location),
          if (notes.isNotEmpty)
            RoadsideSummaryLine(icon: Icons.notes_rounded, text: notes),
          Text(
            isArabic
                ? 'السعر التقديري متاح بعد إعداد التسعير'
                : 'Estimate becomes available when pricing is configured.',
            style: TextStyle(color: muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class RoadsideMapInfoBadge extends StatelessWidget {
  const RoadsideMapInfoBadge({
    super.key,
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: AppThemeDark.primaryColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: AppThemeDark.focusAndButtonColor),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(fontSize: 11)),
        ],
      ),
    );
  }
}

class RoadsideSummaryLine extends StatelessWidget {
  const RoadsideSummaryLine({
    super.key,
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 16, color: AppThemeDark.focusAndButtonColor),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
