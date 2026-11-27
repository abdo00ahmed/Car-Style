class CreateOrderResponse {
  String? orderId;
  int? totalAmount;
  String? currency;
  String? status;
  List<Services>? services;

  CreateOrderResponse(
      {this.orderId,
      this.totalAmount,
      this.currency,
      this.status,
      this.services});

  CreateOrderResponse.fromJson(Map<String, dynamic> json) {
    orderId = json['orderId'];
    totalAmount = json['totalAmount'];
    currency = json['currency'];
    status = json['status'];
    if (json['services'] != null) {
      services = <Services>[];
      json['services'].forEach((v) {
        services!.add(new Services.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final  data =  Map<String, dynamic>();
    data['orderId'] = orderId;
    data['totalAmount'] = totalAmount;
    data['currency'] = currency;
    data['status'] = status;
    if (services != null) {
      data['services'] = services!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Services {
  String? serviceId;
  String? name;
  int? price;
  String? vehicleType;

  Services({this.serviceId, this.name, this.price, this.vehicleType});

  Services.fromJson(Map<String, dynamic> json) {
    serviceId = json['serviceId'];
    name = json['name'];
    price = json['price'];
    vehicleType = json['vehicle_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data =  Map<String, dynamic>();
    data['serviceId'] = serviceId;
    data['name'] = name;
    data['price'] = price;
    data['vehicle_type'] = vehicleType;
    return data;
  }
}