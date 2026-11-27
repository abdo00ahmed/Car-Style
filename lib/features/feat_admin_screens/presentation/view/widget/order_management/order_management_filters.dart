import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';

class OrderManagementFilters extends StatelessWidget {
  const OrderManagementFilters({
    required this.filterOptions,
    required this.selectedFilter,
    required this.refundRequestCount,
    required this.onSearchChanged,
    required this.onFilterSelected,
    super.key,
  });

  final List<String> filterOptions;
  final String selectedFilter;
  final int refundRequestCount;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onFilterSelected;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          style: TextStyle(color: AppThemeDark.textColor, fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Search by Order ID, Transaction, Customer...',
            hintStyle: TextStyle(
              color: AppThemeDark.textColor.withOpacity(0.4),
              fontSize: 13,
            ),
            prefixIcon: Icon(
              Icons.search,
              color: AppThemeDark.textColor.withOpacity(0.5),
            ),
            filled: true,
            fillColor: AppThemeDark.itemColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
          onChanged: (value) => onSearchChanged(value.trim()),
        ),
        const SizedBox(height: 14),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: filterOptions.map((filter) {
              final isSelected = selectedFilter == filter;
              String label = filter;
              if (filter == 'pending') label = context.tr('status_pending');
              if (filter == 'in_progress') {
                label = context.tr('status_in_progress');
              }
              if (filter == 'completed') {
                label = context.tr('status_completed');
              }
              if (filter == 'All') label = context.tr('cat_all');
              if (filter == 'refund_requests') {
                label =
                    '${context.tr('refund_requests')} ($refundRequestCount)';
              }

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(label),
                  selected: isSelected,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppThemeDark.textColor,
                    fontSize: 12,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                  ),
                  selectedColor: AppThemeDark.focusAndButtonColor,
                  backgroundColor: AppThemeDark.itemColor,
                  onSelected: (_) => onFilterSelected(filter),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
