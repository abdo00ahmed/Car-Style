import 'package:motory_project/features/roadside_assistance/domain/entities/roadside_request_entity.dart';

class RoadsideRequestDto {
  final String problem;
  final Location location;
  final String vehicleType;
  final String notes;

  const RoadsideRequestDto({
    required this.problem,
    required this.location,
    required this.vehicleType,
    required this.notes,
  });

  RoadsideRequestEntity toEntity() {
    return RoadsideRequestEntity(
      problem: problem,
      location: RoadsideLocationEntity(
        latitude: location.latitude,
        longitude: location.longitude,
        accuracy: location.accuracy,
        address: location.address,
      ),
      vehicleType: vehicleType,
      notes: notes,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'problem': problem,
      'location': location.toJson(),
      'vehicleType': vehicleType,
      'notes': notes,
    };
  }
}

class Location {
  double latitude;
  double longitude;
  double accuracy;
  String address;
  Location({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.address,
  });
  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'accuracy': accuracy,
      'address': address,
    };
  }
}
