class RoadsideRequestEntity {
  final String problem;
  final RoadsideLocationEntity location;
  final String vehicleType;
  final String notes;

  const RoadsideRequestEntity({
    required this.problem,
    required this.location,
    required this.vehicleType,
    required this.notes,
  });
}

class RoadsideLocationEntity {
  final double latitude;
  final double longitude;
  final double accuracy;
  final String address;

  const RoadsideLocationEntity({
    required this.latitude,
    required this.longitude,
    required this.accuracy,
    required this.address,
  });
}
