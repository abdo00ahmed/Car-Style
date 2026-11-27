import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';

class VehicleTile extends StatelessWidget {
  final DocumentSnapshot<Map<String, dynamic>> vehicle;
  final Map<String, String> fields;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const VehicleTile({
    super.key,
    required this.vehicle,
    required this.fields,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final data = vehicle.data() ?? <String, dynamic>{};
    final title =
        '${data['year'] ?? ''} ${data['make'] ?? ''} ${data['model'] ?? ''}'
            .trim();
    final details = fields.entries
        .where(
          (entry) =>
              entry.key != 'make' &&
              entry.key != 'model' &&
              entry.key != 'year' &&
              (data[entry.key]?.toString().trim().isNotEmpty ?? false),
        )
        .map((entry) => '${entry.value}: ${data[entry.key]}')
        .join('  •  ');

    return Card(
      color: AppThemeDark.itemColor,
      child: ExpansionTile(
        leading: Icon(
          Icons.directions_car,
          color: AppThemeDark.focusAndButtonColor,
        ),
        title: Text(
          title,
          style: TextStyle(
            color: AppThemeDark.textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          '${data['category'] ?? ''}${details.isEmpty ? '' : '  •  $details'}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: AppThemeDark.textColor.withValues(alpha: 0.65),
          ),
        ),
        children: [
          if ((data['imageUrl'] as String? ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Image.network(
                data['imageUrl'] as String,
                height: 150,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    const SizedBox.shrink(),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                fields.entries
                    .where(
                      (entry) =>
                          entry.key != 'imageUrl' &&
                          (data[entry.key]?.toString().trim().isNotEmpty ??
                              false),
                    )
                    .map((entry) => '${entry.value}: ${data[entry.key]}')
                    .join('\n'),
                style: TextStyle(
                  color: AppThemeDark.textColor.withValues(alpha: 0.8),
                ),
              ),
            ),
          ),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: onEdit,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit'),
              ),
              TextButton.icon(
                onPressed: onDelete,
                icon: Icon(Icons.delete_outline, color: AppThemeDark.redColor),
                label: Text(
                  'Delete',
                  style: TextStyle(color: AppThemeDark.redColor),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
