import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:motory_project/features/feat_add_to_cart/data/dto/cart_request_body_dto.dart';

void main() {
  test('serializes services in the API serviceId object format', () {
    final request = CartRequestBodyDto(
      services: [
        Service(serviceId: 'service-1'),
        Service(serviceId: 'service-2'),
      ],
    );

    final json =
        jsonDecode(jsonEncode(request.toJson())) as Map<String, dynamic>;

    expect(json['services'], [
      {'serviceId': 'service-1'},
      {'serviceId': 'service-2'},
    ]);
  });
}
