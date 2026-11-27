import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocationSelectionSheet extends StatefulWidget {
  final String? selectedLocation;
  final ValueChanged<String> onLocationSelected;

  const LocationSelectionSheet({
    super.key,
    required this.selectedLocation,
    required this.onLocationSelected,
  });

  static Future<void> show(
    BuildContext context, {
    required String? selectedLocation,
    required ValueChanged<String> onLocationSelected,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppThemeDark.primaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => LocationSelectionSheet(
        selectedLocation: selectedLocation,
        onLocationSelected: onLocationSelected,
      ),
    );
  }

  @override
  State<LocationSelectionSheet> createState() => _LocationSelectionSheetState();
}

class _LocationSelectionSheetState extends State<LocationSelectionSheet> {
  static const _addresses = [
    'Downtown Auto Care, Central Hub',
    'Doorstep Delivery - Home Address',
    'Workshop Express - East District',
    'Auto Center - West Highway Plaza',
  ];

  final TextEditingController _customAddressController =
      TextEditingController();

  @override
  void dispose() {
    _customAddressController.dispose();
    super.dispose();
  }

  Future<void> _selectLocation(String address) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_location', address);
    await prefs.setString('selected_address', address);
    widget.onLocationSelected(address);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppThemeDark.textColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            context.tr('select_location'),
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          ..._addresses.map((address) {
            final isCurrent = widget.selectedLocation == address;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: isCurrent
                      ? AppThemeDark.focusAndButtonColor.withOpacity(0.15)
                      : AppThemeDark.itemColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.storefront_outlined,
                  color: isCurrent
                      ? AppThemeDark.focusAndButtonColor
                      : AppThemeDark.textColor,
                  size: 20,
                ),
              ),
              title: Text(
                address,
                style: TextStyle(
                  color: isCurrent
                      ? AppThemeDark.focusAndButtonColor
                      : AppThemeDark.textColor,
                  fontSize: 14,
                  fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                ),
              ),
              trailing: isCurrent
                  ? Icon(
                      Icons.check_circle,
                      color: AppThemeDark.focusAndButtonColor,
                    )
                  : null,
              onTap: () => _selectLocation(address),
            );
          }),
          const Divider(height: 24),
          Text(
            context.tr('enter_address'),
            style: TextStyle(
              color: AppThemeDark.textColor.withOpacity(0.7),
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _customAddressController,
                  style: TextStyle(color: AppThemeDark.textColor, fontSize: 14),
                  decoration: InputDecoration(
                    hintText: 'e.g., Building 12, King Fahd Rd',
                    hintStyle: TextStyle(
                      color: AppThemeDark.textColor.withOpacity(0.4),
                      fontSize: 13,
                    ),
                    filled: true,
                    fillColor: AppThemeDark.itemColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppThemeDark.focusAndButtonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                onPressed: () {
                  final address = _customAddressController.text.trim();
                  if (address.isNotEmpty) _selectLocation(address);
                },
                child: Text(
                  context.tr('confirm'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
