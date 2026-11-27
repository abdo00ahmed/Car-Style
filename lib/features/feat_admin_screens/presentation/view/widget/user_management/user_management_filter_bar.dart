import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';

class UserManagementFilterBar extends StatelessWidget {
  const UserManagementFilterBar({
    required this.roles,
    required this.selectedRole,
    required this.roleLabel,
    required this.onRoleSelected,
    super.key,
  });

  final List<String> roles;
  final String selectedRole;
  final String Function(String role) roleLabel;
  final ValueChanged<String> onRoleSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: roles.length,
        itemBuilder: (context, index) {
          final role = roles[index];
          final isSelected = selectedRole == role;
          return Padding(
            padding: EdgeInsets.only(right: context.paddingSmall),
            child: FilterChip(
              label: Text(
                role == 'All' ? 'All' : roleLabel(role),
                style: TextStyle(
                  color: isSelected ? Colors.white : AppThemeDark.textColor,
                  fontSize: context.fontSmall,
                ),
              ),
              backgroundColor: isSelected
                  ? AppThemeDark.pink
                  : AppThemeDark.itemColor,
              onSelected: (_) => onRoleSelected(role),
            ),
          );
        },
      ),
    );
  }
}
