import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';

class OrderDTO {
  final String? id;
  final String? customer;
  final String? type;
  final double? totalAmount;
  final String? mechanic;
  final String? status;
  final String? refundStatus;
  final String? email;
  final String? paymentMethod;
  final String? paymentStatus;
  final String? transactionId;
  final String? vehicle;
  final String? carName;
  final String? carModel;
  final String? address;
  final String? phone;
  final String? notes;
  final String? createdAt;
  final List<OrderItemEntity>? items;

  final List<ServiceIdDTO> serviceIdDTOs;
  OrderDTO({
    required this.id,
    required this.customer,
    required this.type,
    required this.totalAmount,
    required this.mechanic,
    required this.status,
    this.refundStatus,
    required this.email,
    this.paymentMethod,
    this.paymentStatus,
    this.transactionId,
    this.vehicle,
    this.carName,
    this.carModel,
    this.address,
    this.phone,
    this.notes,
    this.createdAt,
    this.items,

    this.serviceIdDTOs = const [],
  });

  factory OrderDTO.fromJson(Map<String, dynamic> json) {
    List<OrderItemEntity> parsedItems = [];
    if (json['items'] != null && json['items'] is List) {
      parsedItems = (json['items'] as List)
          .map(
            (item) => OrderItemEntity.fromJson(Map<String, dynamic>.from(item)),
          )
          .toList();
    }

    List<ServiceIdDTO> parsedServiceIdDTOs = [];
    if (json['serviceIdDTOs'] != null && json['serviceIdDTOs'] is List) {
      parsedServiceIdDTOs = (json['serviceIdDTOs'] as List)
          .map(
            (serviceId) =>
                ServiceIdDTO.fromJson(Map<String, dynamic>.from(serviceId)),
          )
          .toList();
    }

    return OrderDTO(
      id: json['id'] ?? '',
      customer: json['customer'] ?? '',
      type: json['type'] ?? '',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      mechanic: json['mechanic'] ?? 'Not Assigned',
      status: json['status'] ?? 'pending',
      refundStatus: json['refundStatus'],
      email: json['email'] ?? '',
      paymentMethod: json['payment_method'] ?? 'Credit Card',
      paymentStatus: json['payment_status'] ?? 'Paid',
      transactionId: json['transaction_id'] ?? '',
      vehicle: json['vehicle'] ?? '',
      carName: json['carName'],
      carModel: json['carModel'],
      address: json['address'] ?? '',
      phone: json['phone'] ?? '',
      notes: json['notes'] ?? '',
      createdAt: json['created_at'] ?? '',
      items: parsedItems,

      serviceIdDTOs: parsedServiceIdDTOs,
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
      'refundStatus': refundStatus,
      'email': email,
      'payment_method': paymentMethod ?? 'Credit Card',
      'payment_status': paymentStatus ?? 'Paid',
      'transaction_id': transactionId ?? '',
      'vehicle': vehicle ?? '',
      'carName': carName,
      'carModel': carModel,
      'address': address ?? '',
      'phone': phone ?? '',
      'notes': notes ?? '',
      'created_at': createdAt ?? DateTime.now().toIso8601String(),
      'items': items?.map((item) => item.toJson()).toList() ?? [],

      'serviceIdDTOs': serviceIdDTOs
          .map((serviceId) => serviceId.toJson())
          .toList(),
    };
  }

  OrderEntity toEntity() {
    return OrderEntity(
      id: id ?? '',
      customer: customer ?? '',
      type: type ?? '',
      totalAmount: totalAmount ?? 0.0,
      mechanic: mechanic ?? 'Not Assigned',
      status: status ?? 'pending',
      refundStatus: refundStatus,
      email: email ?? '',
      paymentMethod: paymentMethod ?? 'Credit Card',
      paymentStatus: paymentStatus ?? 'Paid',
      transactionId: transactionId ?? '',
      vehicle: vehicle ?? '',
      carName: carName ?? '',
      carModel: carModel ?? '',
      address: address ?? '',
      phone: phone ?? '',
      notes: notes ?? '',
      createdAt: createdAt ?? '',
      items: items ?? [],

      serviceIdEntities: serviceIdDTOs
          .map(
            (serviceIdDTO) =>
                ServiceIdEntity(serviceId: serviceIdDTO.serviceId),
          )
          .toList(),
    );
  }

  OrderDTO copyWith({
    String? id,
    String? customer,
    String? type,
    double? totalAmount,
    String? mechanic,
    String? status,
    String? refundStatus,
    String? email,
    String? paymentMethod,
    String? paymentStatus,
    String? transactionId,
    String? vehicle,
    String? carName,
    String? carModel,
    String? address,
    String? phone,
    String? notes,
    String? createdAt,
    List<OrderItemEntity>? items,
    List<String>? servicesIds,
    List<ServiceIdDTO>? serviceIdDTOs,
  }) {
    return OrderDTO(
      id: id ?? this.id,
      customer: customer ?? this.customer,
      type: type ?? this.type,
      totalAmount: totalAmount ?? this.totalAmount,
      mechanic: mechanic ?? this.mechanic,
      status: status ?? this.status,
      refundStatus: refundStatus ?? this.refundStatus,
      email: email ?? this.email,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      transactionId: transactionId ?? this.transactionId,
      vehicle: vehicle ?? this.vehicle,
      carName: carName ?? this.carName,
      carModel: carModel ?? this.carModel,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      items: items ?? this.items,

      serviceIdDTOs: serviceIdDTOs ?? this.serviceIdDTOs,
    );
  }
}

class ServiceIdDTO {
  final String serviceId;

  ServiceIdDTO({required this.serviceId});

  factory ServiceIdDTO.fromJson(Map<String, dynamic> json) {
    return ServiceIdDTO(serviceId: json['serviceId'] ?? '');
  }

  Map<String, dynamic> toJson() {
    return {'serviceId': serviceId};
  }
}
