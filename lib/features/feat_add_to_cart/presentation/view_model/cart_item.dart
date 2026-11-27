import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';

class CartItem {
  final ServiceEntity service;
  int quantity;

  CartItem({required this.service, this.quantity = 1});

  double get totalPrice => service.price * quantity;

  OrderItemEntity toOrderItemEntity() {
    return OrderItemEntity(
      name: service.name,
      price: service.price,
      quantity: quantity,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': service.id,
    'name': service.name,
    'price': service.price,
    'imageUrl': service.imageUrl,
    'isActive': service.isActive,
    'description': service.description,
    'vehicleType': service.vehicleType,
    'quantity': quantity,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) {
    final service = ServiceEntity(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] ?? '',
      isActive: json['isActive'] ?? true,
      description: json['description'] ?? '',
      vehicleType: json['vehicleType'] ?? json['vehicle_type'] ?? 'any',
    );
    return CartItem(
      service: service,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }
}
