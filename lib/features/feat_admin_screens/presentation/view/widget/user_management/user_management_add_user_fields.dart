import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/constant/user_roles.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';

class UserManagementAddUserFields extends StatelessWidget {
  const UserManagementAddUserFields({
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.selectedRole,
    required this.onRoleChanged,
    super.key,
  });

  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final String selectedRole;
  final ValueChanged<String> onRoleChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _userTextField(context, nameController, 'Full Name'),
        SizedBox(height: context.paddingMedium),
        _userTextField(
          context,
          emailController,
          'Email Address',
          keyboardType: TextInputType.emailAddress,
        ),
        SizedBox(height: context.paddingMedium),
        _userTextField(
          context,
          passwordController,
          'Password',
          obscureText: true,
        ),
        SizedBox(height: context.paddingMedium),
        Container(
          padding: EdgeInsets.symmetric(horizontal: context.paddingSmall),
          decoration: BoxDecoration(
            color: AppThemeDark.itemColor,
            border: Border.all(color: AppThemeDark.pink.withOpacity(0.18)),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButton<String>(
            value: selectedRole,
            dropdownColor: AppThemeDark.secondaryColor,
            isExpanded: true,
            underline: const SizedBox(),
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: context.fontSmall,
            ),
            items: const [
              DropdownMenuItem(
                value: UserRoles.mechanic,
                child: Text('Mechanic'),
              ),
              DropdownMenuItem(value: UserRoles.admin, child: Text('Admin')),
              DropdownMenuItem(
                value: UserRoles.customer,
                child: Text('Customer'),
              ),
              DropdownMenuItem(
                value: UserRoles.customerService,
                child: Text('Customer Service'),
              ),
              DropdownMenuItem(
                value: UserRoles.roadsideWorker,
                child: Text('Roadside Worker'),
              ),
            ],
            onChanged: (value) {
              if (value != null) onRoleChanged(value);
            },
          ),
        ),
      ],
    );
  }

  Widget _userTextField(
    BuildContext context,
    TextEditingController controller,
    String hintText, {
    TextInputType? keyboardType,
    bool obscureText = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: TextStyle(
        color: AppThemeDark.textColor,
        fontSize: context.fontSmall,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(
          color: AppThemeDark.textColor.withOpacity(0.65),
          fontSize: context.fontSmall,
        ),
        filled: true,
        fillColor: AppThemeDark.itemColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppThemeDark.pink.withOpacity(0.18)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppThemeDark.pink.withOpacity(0.18)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppThemeDark.pink),
        ),
      ),
    );
  }
}
