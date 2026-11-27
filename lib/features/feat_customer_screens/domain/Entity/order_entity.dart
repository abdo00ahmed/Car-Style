class OrderItemEntity {
  final String name;
  final double price;
  final int quantity;

  OrderItemEntity({required this.name, required this.price, this.quantity = 1});

  double get totalPrice => price * quantity;

  Map<String, dynamic> toJson() => {
    'name': name,
    'price': price,
    'quantity': quantity,
  };

  factory OrderItemEntity.fromJson(Map<String, dynamic> json) =>
      OrderItemEntity(
        name: json['name'] ?? '',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
      );
}

class OrderEntity {
  final String id;
  final String customer;
  final String type;
  final double totalAmount;
  final String mechanic;
  final String status;
  final String? refundStatus;
  final String email;
  final String paymentMethod;
  final String paymentStatus;
  final String transactionId;
  final String vehicle;
  final String carName;
  final String carModel;
  final String address;
  final String phone;
  final String notes;
  final String createdAt;
  final List<OrderItemEntity> items;
  final List<ServiceIdEntity> serviceIdEntities;
  OrderEntity({
    required this.id,
    required this.customer,
    required this.type,
    required this.totalAmount,
    required this.mechanic,
    required this.status,
    this.refundStatus,
    required this.email,
    this.paymentMethod = 'Credit Card',
    this.paymentStatus = 'Paid',
    this.transactionId = '',
    this.vehicle = '',
    this.carName = '',
    this.carModel = '',
    this.address = '',
    this.phone = '',
    this.notes = '',
    this.createdAt = '',
    this.items = const [],
    this.serviceIdEntities = const [],
  });

  bool get isRefundRequestPending {
    final normalizedStatus = refundStatus?.trim().toLowerCase().replaceAll(
      ' ',
      '_',
    );
    return const {
      'requested',
      'refund_requested',
      'refund_request_pending',
      'under_review',
      'refund_under_review',
      'refund_is_under_review',
    }.contains(normalizedStatus);
  }
}

class ServiceIdEntity {
  final String serviceId;

  ServiceIdEntity({required this.serviceId});

  factory ServiceIdEntity.fromJson(Map<String, dynamic> json) {
    return ServiceIdEntity(serviceId: json['serviceId'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'serviceId': serviceId};
  }
}
