import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';

class ServiceDTO {
  static const String collection = 'services';

  final String? id;
  final String? name;
  final double? price;
  final String? imageUrl;
  final bool? isActive;
  final String? description;

  ServiceDTO({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.isActive,
    required this.description,
  });

  factory ServiceDTO.fromJson(Map<String, dynamic> json) {
    return ServiceDTO(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['imageUrl'] ?? '',
      isActive: json['isActive'] ?? true,
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'imageUrl': imageUrl,
      'isActive': isActive,
      'description': description,
    };
  }

  ServiceDTO copyWith({
    String? id,
    String? name,
    double? price,
    String? imageUrl,
    bool? isActive,
    String? description,
  }) {
    return ServiceDTO(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      description: description ?? this.description,
    );
  }

  ServiceEntity toEntity() {
    return ServiceEntity(
      id: id ?? '',
      name: name ?? '',
      price: price ?? 0.0,
      imageUrl: imageUrl ?? '',
      isActive: isActive ?? true,
      description: description ?? '',
    );
  }
}
