import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/constant/user_roles.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';

class UserManagementUserCard extends StatelessWidget {
  const UserManagementUserCard({
    required this.user,
    required this.roleLabel,
    required this.onToggleAdmin,
    required this.onToggleRoadsideWorker,
    required this.onToggleBan,
    required this.onDelete,
    super.key,
  });

  final RegisterUserEntity user;
  final String Function(String role) roleLabel;
  final VoidCallback onToggleAdmin;
  final VoidCallback onToggleRoadsideWorker;
  final VoidCallback onToggleBan;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final isBanned = user.isBaned;

    return Container(
      margin: EdgeInsets.only(bottom: context.paddingMedium),
      padding: EdgeInsets.all(context.paddingMedium),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppThemeDark.pink.withOpacity(0.18),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppThemeDark.isLight
                ? Colors.black.withOpacity(0.05)
                : Colors.black.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.userName,
                      style: TextStyle(
                        color: AppThemeDark.textColor,
                        fontSize: context.fontMedium,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: context.paddingSmall / 2),
                    Text(
                      user.email,
                      style: TextStyle(
                        color: AppThemeDark.textColor.withOpacity(0.7),
                        fontSize: context.fontSmall,
                      ),
                    ),
                    if (isBanned)
                      Padding(
                        padding: EdgeInsets.only(top: context.paddingSmall / 2),
                        child: Text(
                          'Banned',
                          style: TextStyle(
                            color: AppThemeDark.redColor,
                            fontSize: context.fontSmall,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.paddingSmall,
                  vertical: context.paddingSmall / 2,
                ),
                decoration: BoxDecoration(
                  color: user.role == 'admin'
                      ? AppThemeDark.pink
                      : AppThemeDark.focusAndButtonColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  roleLabel(user.role),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.fontSmall,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: context.paddingMedium),
          Wrap(
            spacing: context.paddingSmall,
            runSpacing: context.paddingSmall,
            children: [
              _UserActionButton(
                label: user.role == UserRoles.admin
                    ? 'Remove Admin'
                    : 'Make Admin',
                color: user.role == UserRoles.admin
                    ? AppThemeDark.redColor
                    : AppThemeDark.pink,
                onPressed: onToggleAdmin,
              ),
              _UserActionButton(
                label: user.role == UserRoles.roadsideWorker
                    ? 'Remove Roadside Worker'
                    : 'Make Roadside Worker',
                color: user.role == UserRoles.roadsideWorker
                    ? AppThemeDark.redColor
                    : AppThemeDark.focusAndButtonColor,
                onPressed: onToggleRoadsideWorker,
              ),
              _UserActionButton(
                label: isBanned ? 'Unban User' : 'Ban User',
                color: isBanned
                    ? AppThemeDark.greenColor
                    : AppThemeDark.redColor,
                onPressed: onToggleBan,
              ),
              _UserActionButton(
                label: 'Delete User',
                color: AppThemeDark.redColor,
                onPressed: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _UserActionButton extends StatelessWidget {
  const _UserActionButton({
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final String label;
  final Color color;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: onPressed,
        child: Text(
          label,
          style: TextStyle(color: Colors.white, fontSize: context.fontSmall),
        ),
      ),
    );
  }
}
