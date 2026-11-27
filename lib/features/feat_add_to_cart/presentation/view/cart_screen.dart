import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_cubit.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_states.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/widgets/cart_empty_state.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/widgets/cart_item_card.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/widgets/cart_order_summary.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/widgets/selected_vehicle_banner.dart';
import 'package:motory_project/features/feat_payment/presentation/view/payment_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String? _selectedVehicle;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;

    setState(() {
      _selectedVehicle = prefs.getString('selected_vehicle');
    });
  }

  void _proceedToCheckout(CartState state) {
    if (_selectedVehicle == null || _selectedVehicle!.isEmpty) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: AppThemeDark.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            context.tr('vehicle_required'),
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            context.tr('vehicle_required_desc'),
            style: TextStyle(color: AppThemeDark.textColor.withOpacity(0.8)),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppThemeDark.focusAndButtonColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(context, '/customer');
              },
              child: Text(
                context.tr('select_vehicle'),
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
      );
      return;
    } else {
      context.read<CartCubit>().loadCartFromPrefs();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentScreen(
            cartItems: state.items,
            customTotal: state.grandTotal,
          ),
        ),
      );
    }
  }

  void _confirmClearCart() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppThemeDark.primaryColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          context.tr('clear_cart'),
          style: TextStyle(
            color: AppThemeDark.textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Text(
          context.tr('clear_cart_confirm'),
          style: TextStyle(color: AppThemeDark.textColor.withOpacity(0.8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(
              context.tr('cancel'),
              style: TextStyle(color: AppThemeDark.textColor.withOpacity(0.6)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemeDark.redColor,
            ),
            onPressed: () {
              context.read<CartCubit>().clearCart();
              Navigator.pop(dialogContext);
            },
            child: Text(
              context.tr('clear_cart'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _goBackOrToCustomer() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushReplacementNamed(context, '/customer');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      appBar: AppBar(
        backgroundColor: AppThemeDark.primaryColor,
        elevation: 0,
        title: Text(
          context.tr('shopping_cart'),
          style: TextStyle(
            color: AppThemeDark.textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: AppThemeDark.textColor),
          onPressed: _goBackOrToCustomer,
        ),
        actions: [
          BlocBuilder<CartCubit, CartState>(
            builder: (context, state) {
              if (state.isEmpty) return const SizedBox();
              return IconButton(
                icon: Icon(
                  Icons.delete_sweep_outlined,
                  color: AppThemeDark.redColor,
                ),
                tooltip: context.tr('clear_cart'),
                onPressed: _confirmClearCart,
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          if (state.isEmpty) {
            return CartEmptyState(onBrowseServices: _goBackOrToCustomer);
          }

          return Column(
            children: [
              if (_selectedVehicle != null)
                SelectedVehicleBanner(vehicle: _selectedVehicle!),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) =>
                      CartItemCard(item: state.items[index]),
                ),
              ),
              CartOrderSummary(
                state: state,
                onCheckout: () => _proceedToCheckout(state),
              ),
            ],
          );
        },
      ),
    );
  }
}
