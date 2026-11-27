import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/cart_item.dart';

class CartState {
  final List<CartItem> items;

  const CartState({this.items = const []});

  List<String> get servicesIds => items
      .expand((item) => List.filled(item.quantity, item.service.id))
      .toList(growable: false);

  int get totalItemsCount =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);

  double get deliveryFee => (subtotal > 0 && subtotal < 100) ? 15.0 : 0.0;

  double get grandTotal => subtotal + deliveryFee;

  bool get isEmpty => items.isEmpty;
}
