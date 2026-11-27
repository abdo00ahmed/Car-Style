import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';

class VehicleFormFields extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final Map<String, String> fields;
  final Map<String, TextEditingController> controllers;

  const VehicleFormFields({
    super.key,
    required this.formKey,
    required this.fields,
    required this.controllers,
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final field in fields.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: controllers[field.key],
                  minLines: field.key == 'description' ? 3 : 1,
                  maxLines: field.key == 'description' ? 5 : 1,
                  keyboardType:
                      field.key == 'year' || field.key == 'mileage'
                      ? TextInputType.number
                      : TextInputType.text,
                  style: TextStyle(color: AppThemeDark.textColor),
                  decoration: InputDecoration(
                    labelText: field.value,
                    labelStyle: TextStyle(
                      color: AppThemeDark.textColor.withValues(alpha: 0.7),
                    ),
                    filled: true,
                    fillColor: AppThemeDark.itemColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  validator: const [
                    'category',
                    'make',
                    'model',
                    'year',
                  ].contains(field.key)
                      ? (value) => value == null || value.trim().isEmpty
                            ? 'Required'
                            : null
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
