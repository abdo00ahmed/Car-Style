import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_customer_screens/data/order_dto/order_dto.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_cubit.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_states.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/cart_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Localization Tests', () {
    test('English translations work correctly', () {
      final locEn = AppLocalizations(const Locale('en'));
      expect(locEn.translate('shopping_cart'), 'Shopping Cart');
      expect(locEn.translate('all_services'), 'All Services & Products');
      expect(locEn.translate('payment_method'), 'Payment Method');
    });

    test('Arabic translations work correctly', () {
      final locAr = AppLocalizations(const Locale('ar'));
      expect(locAr.translate('shopping_cart'), 'سلة المشتريات');
      expect(locAr.translate('all_services'), 'جميع الخدمات وقطع الغيار');
      expect(locAr.translate('payment_method'), 'طريقة الدفع');
    });
  });

  group('Cart Logic Tests', () {
    test('requires a selected vehicle before adding items', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final cartCubit = CartCubit();
      final service = ServiceEntity(
        id: 's1',
        name: 'Oil Change',
        price: 45.0,
        imageUrl: '',
        isActive: true,
        description: 'Engine oil service',
      );

      expect(await cartCubit.addToCart(service), isFalse);
      expect(cartCubit.state.items, isEmpty);

      await prefs.setString('selected_vehicle', 'Toyota Camry');
      expect(await cartCubit.addToCart(service), isTrue);
      expect(cartCubit.state.totalItemsCount, 1);
      await cartCubit.close();
    });

    test('CartItem and CartState calculate totals accurately', () {
      final service1 = ServiceEntity(
        id: 's1',
        name: 'Oil Change 5W-30',
        price: 45.0,
        imageUrl: '',
        isActive: true,
        description: 'Engine oil service',
      );
      final service2 = ServiceEntity(
        id: 's2',
        name: 'Air Filter Replacement',
        price: 25.0,
        imageUrl: '',
        isActive: true,
        description: 'Cabin and engine filter',
      );

      final item1 = CartItem(service: service1, quantity: 2); // 90.0
      final item2 = CartItem(service: service2, quantity: 1); // 25.0

      final state = CartState(items: [item1, item2]);

      expect(state.totalItemsCount, 3);
      expect(state.servicesIds, ['s1', 's1', 's2']);
      expect(state.subtotal, 115.0);
      expect(state.deliveryFee, 0.0); // Free delivery when subtotal >= 100
      expect(state.grandTotal, 115.0);
    });

    test('CartState applies handling fee when subtotal is under threshold', () {
      final service = ServiceEntity(
        id: 's1',
        name: 'Spark Plug Check',
        price: 40.0,
        imageUrl: '',
        isActive: true,
        description: 'Inspection',
      );

      final item = CartItem(service: service, quantity: 1);
      final state = CartState(items: [item]);

      expect(state.subtotal, 40.0);
      expect(state.deliveryFee, 15.0);
      expect(state.grandTotal, 55.0);
    });
  });

  group('Order & Transaction Metadata Tests', () {
    test(
      'OrderDTO properly serializes and deserializes transaction and cart details',
      () {
        final dto = OrderDTO(
          id: 'order_123',
          customer: 'Ahmed Ali',
          type: 'Oil Change & Brake Inspection',
          totalAmount: 120.0,
          mechanic: 'tech@carstyle.com',
          status: 'pending',
          email: 'ahmed@example.com',
          paymentMethod: 'Credit Card',
          paymentStatus: 'Paid',
          transactionId: 'TXN-98472918',
          vehicle: 'Toyota Camry 2024',
          address: 'Downtown Hub, Lane 4',
          phone: '+966500000000',
          notes: 'Check front brakes',
          createdAt: '2026-10-07T12:00:00Z',
          servicesIds: ['service_oil', 'service_brakes'],
          items: [
            OrderItemEntity(name: 'Oil Change', price: 70.0, quantity: 1),
            OrderItemEntity(name: 'Brake Pads', price: 50.0, quantity: 1),
          ],
        );

        final json = dto.toJson();
        expect(json['transaction_id'], 'TXN-98472918');
        expect(json['payment_method'], 'Credit Card');
        expect(json['payment_status'], 'Paid');
        expect(json['vehicle'], 'Toyota Camry 2024');
        expect((json['items'] as List).length, 2);
        expect(json['servicesIds'], ['service_oil', 'service_brakes']);

        final reconstructed = OrderDTO.fromJson(json);
        expect(reconstructed.id, 'order_123');
        expect(reconstructed.transactionId, 'TXN-98472918');
        expect(reconstructed.items?.length, 2);
        expect(reconstructed.items?.first.name, 'Oil Change');
        expect(reconstructed.servicesIds, ['service_oil', 'service_brakes']);
      },
    );

    test('OrderDTO defaults servicesIds when older order data omits them', () {
      final dto = OrderDTO.fromJson({
        'id': 'legacy_order',
        'customer': 'Ahmed Ali',
        'type': 'Oil Change',
        'total_amount': 70.0,
        'mechanic': 'Not Assigned',
        'status': 'pending',
        'email': 'ahmed@example.com',
      });

      expect(dto.servicesIds, isEmpty);
      expect(dto.toEntity().servicesIds, isEmpty);
    });
  });
}
