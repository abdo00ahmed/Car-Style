import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/vehicle_management/vehicle_form_fields.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/vehicle_management/vehicle_tile.dart';

class VehicleManagementScreen extends StatefulWidget {
  const VehicleManagementScreen({super.key});

  @override
  State<VehicleManagementScreen> createState() =>
      _VehicleManagementScreenState();
}

class _VehicleManagementScreenState extends State<VehicleManagementScreen> {
  static const _fields = <String, String>{
    'category': 'Category',
    'make': 'Make / Brand',
    'model': 'Model',
    'year': 'Year',
    'trim': 'Trim',
    'engine': 'Engine',
    'transmission': 'Transmission',
    'fuelType': 'Fuel type',
    'drivetrain': 'Drivetrain',
    'color': 'Color',
    'vin': 'VIN',
    'licensePlate': 'License plate',
    'mileage': 'Mileage',
    'description': 'Description',
    'imageUrl': 'Image URL',
  };

  final _vehicles = FirebaseFirestore.instance.collection('vehicles');

  Future<void> _showVehicleForm({
    DocumentSnapshot<Map<String, dynamic>>? vehicle,
  }) async {
    final formKey = GlobalKey<FormState>();
    final data = vehicle?.data() ?? <String, dynamic>{};
    final controllers = {
      for (final field in _fields.keys)
        field: TextEditingController(text: data[field]?.toString() ?? ''),
    };

    try {
      final saved = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppThemeDark.primaryColor,
          title: Text(
            vehicle == null ? 'Add Vehicle' : 'Edit Vehicle',
            style: TextStyle(color: AppThemeDark.textColor),
          ),
          content: SizedBox(
            width: 520,
            child: VehicleFormFields(
              formKey: formKey,
              fields: _fields,
              controllers: controllers,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(
                'Cancel',
                style: TextStyle(color: AppThemeDark.textColor),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppThemeDark.focusAndButtonColor,
              ),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );

      if (saved != true || !mounted) return;
      final vehicleData = {
        for (final entry in controllers.entries)
          entry.key: entry.value.text.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (vehicle == null) {
        vehicleData['createdAt'] = FieldValue.serverTimestamp();
        await _vehicles.add(vehicleData);
      } else {
        await vehicle.reference.update(vehicleData);
      }
      _showMessage(vehicle == null ? 'Vehicle added' : 'Vehicle updated');
    } catch (error) {
      if (mounted) {
        _showMessage('Could not save vehicle: $error', isError: true);
      }
    } finally {
      for (final controller in controllers.values) {
        controller.dispose();
      }
    }
  }

  Future<void> _deleteVehicle(
    DocumentSnapshot<Map<String, dynamic>> vehicle,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppThemeDark.primaryColor,
        title: Text(
          'Delete vehicle?',
          style: TextStyle(color: AppThemeDark.textColor),
        ),
        content: Text(
          'This vehicle record will be permanently removed.',
          style: TextStyle(
            color: AppThemeDark.textColor.withValues(alpha: 0.8),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(
              'Delete',
              style: TextStyle(color: AppThemeDark.redColor),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    try {
      await vehicle.reference.delete();
      _showMessage('Vehicle deleted');
    } catch (error) {
      if (mounted) {
        _showMessage('Could not delete vehicle: $error', isError: true);
      }
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? AppThemeDark.redColor
            : AppThemeDark.greenColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      appBar: AppBar(
        backgroundColor: AppThemeDark.primaryColor,
        title: Text(
          'Vehicle Management',
          style: TextStyle(color: AppThemeDark.textColor),
        ),
        actions: [
          IconButton(
            tooltip: 'Add vehicle',
            onPressed: () => _showVehicleForm(),
            icon: Icon(Icons.add, color: AppThemeDark.focusAndButtonColor),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: _vehicles.orderBy('make').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Could not load vehicles: ${snapshot.error}',
                style: TextStyle(color: AppThemeDark.textColor),
                textAlign: TextAlign.center,
              ),
            );
          }
          if (!snapshot.hasData) {
            return Center(
              child: CircularProgressIndicator(
                color: AppThemeDark.focusAndButtonColor,
              ),
            );
          }

          final vehicles = snapshot.data!.docs;
          if (vehicles.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.directions_car_outlined,
                    size: 48,
                    color: AppThemeDark.textColor.withValues(alpha: 0.5),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'No vehicles added yet',
                    style: TextStyle(color: AppThemeDark.textColor),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () => _showVehicleForm(),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Vehicle'),
                  ),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: vehicles.length,
            separatorBuilder: (context, index) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final vehicle = vehicles[index];
              return VehicleTile(
                vehicle: vehicle,
                fields: _fields,
                onEdit: () => _showVehicleForm(vehicle: vehicle),
                onDelete: () => _deleteVehicle(vehicle),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppThemeDark.focusAndButtonColor,
        onPressed: () => _showVehicleForm(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

}
