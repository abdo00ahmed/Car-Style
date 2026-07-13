import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';

class OrderDTO {
  final String? id;
  final String? customer;
  final String? type;
  final double? totalAmount;
  final String? mechanic;
  final String? status;
  final String? email;
  OrderDTO({
    required this.id,
    required this.customer,
    required this.type,
    required this.totalAmount,
    required this.mechanic,
    required this.status,
    required this.email,
  });

  factory OrderDTO.fromJson(Map<String, dynamic> json) {
    return OrderDTO(
      id: json['id'] ?? '',
      customer: json['customer'] ?? '',
      type: json['type'] ?? '',
      totalAmount: json['total_amount'] ?? 0.0,
      mechanic: json['mechanic'] ?? 'Not assigned',
      status: json['status'] ?? 'Pending',
      email: json['email'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customer': customer,
      'type': type,
      'total_amount': totalAmount,
      'mechanic': mechanic,
      'status': status,
      'email': email,
    };
  }

  OrderEntity toEntity() {
    return OrderEntity(
      id: id ?? '',
      customer: customer ?? '',
      type: type ?? '',
      totalAmount: totalAmount ?? 0.0,
      mechanic: mechanic ?? 'Not assigned',
      status: status ?? '',
      email: email ?? '',
    );
  }

  OrderDTO copyWith({
    String? id,
    String? customer,
    String? type,
    double? totalAmount,
    String? mechanic,
    String? status,
    String? email,
  }) {
    return OrderDTO(
      id: id ?? this.id,
      customer: customer ?? this.customer,
      type: type ?? this.type,
      totalAmount: totalAmount ?? this.totalAmount,
      mechanic: mechanic ?? this.mechanic,
      status: status ?? this.status,
      email: email ?? this.email,
    );
  }
}
