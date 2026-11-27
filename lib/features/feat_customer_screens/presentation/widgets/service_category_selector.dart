import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';

class ServiceCategorySelector extends StatelessWidget {
  final List<String> categoryKeys;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const ServiceCategorySelector({
    super.key,
    required this.categoryKeys,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(categoryKeys.length, (index) {
          final isSelected = selectedIndex == index;
          final title = context.tr(categoryKeys[index]);
          return GestureDetector(
            onTap: () => onSelected(index),
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppThemeDark.focusAndButtonColor
                    : AppThemeDark.itemColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppThemeDark.focusAndButtonColor
                      : AppThemeDark.textColor.withOpacity(0.08),
                ),
              ),
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected ? Colors.white : AppThemeDark.textColor,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
