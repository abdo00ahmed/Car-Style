import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/widgets/service_card.dart';

class ServicesGrid extends StatelessWidget {
  final List<ServiceEntity> services;
  final ValueChanged<ServiceEntity> onAddToCart;
  final ValueChanged<ServiceEntity> onBookNow;

  const ServicesGrid({
    super.key,
    required this.services,
    required this.onAddToCart,
    required this.onBookNow,
  });

  @override
  Widget build(BuildContext context) {
    if (services.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'No services found in this category',
            style: TextStyle(color: AppThemeDark.textColor.withOpacity(0.5)),
          ),
        ),
      );
    }

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.76,
        crossAxisSpacing: 14,
        mainAxisSpacing: 14,
      ),
      itemCount: services.length,
      itemBuilder: (context, index) {
        final service = services[index];
        return ServiceCard(
          service: service,
          onAddToCart: () => onAddToCart(service),
          onBookNow: () => onBookNow(service),
        );
      },
    );
  }
}
