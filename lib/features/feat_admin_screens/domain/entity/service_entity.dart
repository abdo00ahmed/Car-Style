import 'package:motory_project/features/feat_admin_screens/data/dto/service_dto.dart';

class ServiceEntity {
  final String id;
  final String name;
  final double price;
  final String imageUrl;
  final bool isActive;
  final String description;
  final String vehicleType;

  ServiceEntity({
    required this.id,
    required this.name,
    required this.price,
    required this.imageUrl,
    required this.isActive,
    required this.description,
    this.vehicleType = 'any',
  });
  ServiceDTO toDTO() {
    return ServiceDTO(
      description: description,
      id: id,
      imageUrl: imageUrl,
      isActive: isActive,
      name: name,
      price: price,
      vehicleType: vehicleType,
    );
  }
}
