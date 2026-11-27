import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';

class ServiceFormFields extends StatelessWidget {
  const ServiceFormFields({
    required this.nameController,
    required this.priceController,
    required this.imageController,
    required this.descriptionController,
    required this.vehicleType,
    required this.vehicleTypes,
    required this.onVehicleTypeChanged,
    required this.isActive,
    required this.onActiveChanged,
    super.key,
  });

  final TextEditingController nameController;
  final TextEditingController priceController;
  final TextEditingController imageController;
  final TextEditingController descriptionController;
  final String vehicleType;
  final List<String> vehicleTypes;
  final ValueChanged<String?> onVehicleTypeChanged;
  final bool isActive;
  final ValueChanged<bool> onActiveChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildTextField(context, 'Service Name', nameController),
        SizedBox(height: context.paddingSmall),
        _buildTextField(context, 'Price', priceController),
        SizedBox(height: context.paddingSmall),
        _buildTextField(context, 'Image URL', imageController),
        SizedBox(height: context.paddingSmall),
        _buildTextField(context, 'Description', descriptionController),
        SizedBox(height: context.paddingSmall),
        _buildVehicleTypeDropdown(context),
        SizedBox(height: context.paddingMedium),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Status: ${isActive ? 'Active' : 'Inactive'}',
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: context.fontSmall,
              ),
            ),
            Switch(
              value: isActive,
              onChanged: onActiveChanged,
              activeColor: AppThemeDark.greenColor,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTextField(
    BuildContext context,
    String label,
    TextEditingController controller,
  ) {
    return TextField(
      controller: controller,
      style: TextStyle(
        color: AppThemeDark.textColor,
        fontSize: context.fontSmall,
      ),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: TextStyle(
          color: AppThemeDark.textColor,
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

  Widget _buildVehicleTypeDropdown(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: vehicleType,
      decoration: InputDecoration(
        labelText: 'Vehicle type',
        labelStyle: TextStyle(color: AppThemeDark.textColor),
        filled: true,
        fillColor: AppThemeDark.itemColor,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
      dropdownColor: AppThemeDark.itemColor,
      style: TextStyle(color: AppThemeDark.textColor),
      items: vehicleTypes
          .map(
            (type) => DropdownMenuItem(
              value: type,
              child: Text(type == 'any' ? 'Any vehicle' : type),
            ),
          )
          .toList(),
      onChanged: onVehicleTypeChanged,
    );
  }
}
