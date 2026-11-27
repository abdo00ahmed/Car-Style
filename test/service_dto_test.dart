import 'package:flutter_test/flutter_test.dart';
import 'package:motory_project/features/feat_admin_screens/data/dto/service_dto.dart';

void main() {
  group('ServiceDTO vehicle type', () {
    test('round trips the vehicle_type field used by the order API', () {
      final dto = ServiceDTO.fromJson({
        'id': 'service-1',
        'name': 'Oil change',
        'price': 50,
        'imageUrl': '',
        'isActive': true,
        'description': '',
        'vehicle_type': 'Sedan',
      });

      expect(dto.vehicleType, 'Sedan');
      expect(dto.toJson()['vehicle_type'], 'Sedan');
      expect(dto.toEntity().vehicleType, 'Sedan');
    });

    test('defaults older services without a vehicle type to any', () {
      final dto = ServiceDTO.fromJson({
        'id': 'service-2',
        'name': 'General inspection',
        'price': 50,
        'imageUrl': '',
        'isActive': true,
        'description': '',
      });

      expect(dto.vehicleType, 'any');
      expect(dto.toJson()['vehicle_type'], 'any');
    });
  });
}
