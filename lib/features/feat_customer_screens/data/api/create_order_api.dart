import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_add_to_cart/data/network/create_order_network.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_dto/order_dto.dart';

@injectable
class CreateOrderApi {
  final String createOrderURI =
      'https://firebase-admin-ntf.runasp.net/api/orders';

  Future<CreateOrderNetworkResult<OrderDTO>> createOrder({
    required OrderDTO orderDTO,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return CreateOrderError<OrderDTO>(
        'Cannot create API order: no Firebase user is signed in.',
      );
    }

    final idToken = await user.getIdToken(true);
    if (idToken == null || idToken.isEmpty) {
      return CreateOrderError<OrderDTO>(
        'Cannot create API order: Firebase ID token is unavailable.',
      );
    }

    final response = await http.post(
      Uri.parse(createOrderURI),
      body: jsonEncode(_toRequestBody(orderDTO)),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $idToken',
      },
    );
    switch (response.statusCode) {
      case 201:
        final body = jsonDecode(response.body);
        if (body is! Map<String, dynamic>) {
          return CreateOrderError<OrderDTO>(
            'The order API returned an invalid response body.',
          );
        }
        return CreateOrderSuccess<OrderDTO>(OrderDTO.fromJson(body));
      default:
        final responseDetails = response.body.trim();
        return CreateOrderError<OrderDTO>(
          'HTTP ${response.statusCode}: '
          '${responseDetails.isNotEmpty ? responseDetails : response.reasonPhrase ?? "Unknown error"}',
        );
    }
  }

  Map<String, dynamic> _toRequestBody(OrderDTO orderDTO) {
    return {
      'services': orderDTO.serviceIdDTOs
          .map((service) => {'serviceId': service.serviceId})
          .toList(),
      'vehicle': orderDTO.vehicle,
      if (orderDTO.customer?.isNotEmpty == true)
        'customer': orderDTO.customer,
      if (orderDTO.type?.isNotEmpty == true) 'type': orderDTO.type,
      if (orderDTO.paymentMethod?.isNotEmpty == true)
        'payment_method': orderDTO.paymentMethod,
      if (orderDTO.transactionId?.isNotEmpty == true)
        'transaction_id': orderDTO.transactionId,
      if (orderDTO.carName?.isNotEmpty == true) 'car': orderDTO.carName,
      if (orderDTO.carModel?.isNotEmpty == true)
        'car_mode': orderDTO.carModel,
      if (orderDTO.address?.isNotEmpty == true)
        'location': orderDTO.address,
      if (orderDTO.phone?.isNotEmpty == true) 'phone': orderDTO.phone,
      if (orderDTO.notes?.isNotEmpty == true) 'notes': orderDTO.notes,
    };
  }
}
