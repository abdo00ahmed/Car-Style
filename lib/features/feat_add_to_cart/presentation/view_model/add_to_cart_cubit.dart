import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:motory_project/features/feat_customer_screens/data/api/create_order_api.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_states.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/cart_item.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:shared_preferences/shared_preferences.dart';

@injectable
class CartCubit extends Cubit<CartState> {
  static const String _prefCartKey = 'user_shopping_cart_v1';
  CreateOrderApi api;
  CartCubit({required this.api}) : super(const CartState()) {
    loadCartFromPrefs();
  }

  Future<void> loadCartFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefCartKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as List;
        final list = decoded
            .map((item) => CartItem.fromJson(Map<String, dynamic>.from(item)))
            .toList();
        emit(CartState(items: list));
      }
    } catch (_) {}
  }

  Future<void> _saveCartToPrefs(List<CartItem> items) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
      await prefs.setString(_prefCartKey, encoded);
    } catch (_) {}
  }

  Future<bool> addToCart(ServiceEntity service, {int quantity = 1}) async {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getString('selected_vehicle') == null) return false;

    final currentList = List<CartItem>.from(state.items);
    final index = currentList.indexWhere(
      (item) => item.service.id == service.id,
    );

    if (index >= 0) {
      currentList[index].quantity += quantity;
    } else {
      currentList.add(CartItem(service: service, quantity: quantity));
    }

    emit(CartState(items: currentList));
    await _saveCartToPrefs(currentList);
    return true;
  }

  void removeFromCart(String serviceId) {
    final currentList = List<CartItem>.from(state.items);
    currentList.removeWhere((item) => item.service.id == serviceId);
    emit(CartState(items: currentList));
    _saveCartToPrefs(currentList);
  }

  void updateQuantity(String serviceId, int newQuantity) {
    final currentList = List<CartItem>.from(state.items);
    final index = currentList.indexWhere(
      (item) => item.service.id == serviceId,
    );

    if (index >= 0) {
      if (newQuantity <= 0) {
        currentList.removeAt(index);
      } else {
        currentList[index].quantity = newQuantity;
      }
      emit(CartState(items: currentList));
      _saveCartToPrefs(currentList);
    }
  }

  void clearCart() {
    emit(const CartState(items: []));
    _saveCartToPrefs([]);
  }

  bool isInCart(String serviceId) {
    return state.items.any((item) => item.service.id == serviceId);
  }

  int getQuantity(String serviceId) {
    final index = state.items.indexWhere(
      (item) => item.service.id == serviceId,
    );
    if (index >= 0) {
      return state.items[index].quantity;
    }
    return 0;
  }
}
