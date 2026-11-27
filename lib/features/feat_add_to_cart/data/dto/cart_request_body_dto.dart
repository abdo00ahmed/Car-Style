class CartRequestBodyDto {
  List<Service>? services;
  String? vehicle;
  String? car;
  String? carMode;
  String? location;
  String? mechanic;
  CartRequestBodyDto({
    this.services,
    this.vehicle,
    this.car,
    this.carMode,
    this.location,
    this.mechanic,
  });
  Map<String, dynamic> toJson() {
    return {
      if (services != null)
        'services': services!.map((service) => service.toJson()).toList(),
      'vehicle': vehicle,
      'car': car,
      'carMode': carMode,
      'location': location,
      'mechanic': mechanic,
    };
  }
}

class Service {
  String? serviceId;
  Service({this.serviceId});
  Map<String, dynamic> toJson() {
    return {'serviceId': serviceId};
  }
}
