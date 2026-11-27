import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_admin_screens/domain/entity/service_entity.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_cubit.dart';
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/cart_item.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit_states.dart';
import 'package:motory_project/features/feat_payment/presentation/view_model/payment_cubit.dart';
import 'package:motory_project/features/feat_payment/presentation/view_model/payment_cubit_states.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

part 'widgets/payment_order_widgets.dart';
part 'widgets/payment_method_widgets.dart';

class PaymentScreen extends StatefulWidget {
  final ServiceEntity? service;
  final List<CartItem>? cartItems;
  final double? customTotal;

  const PaymentScreen({
    super.key,
    this.service,
    this.cartItems,
    this.customTotal,
  }) : assert(
         service != null || (cartItems != null && cartItems.length > 0),
         'Either service or cartItems must be provided',
       );

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen>
    with _PaymentOrderWidgets, _PaymentMethodWidgets {
  @override
  int _selectedPaymentMethod = 0; // 0: Card, 1: Cash, 2: Digital Wallet

  // Delivery & Contact info
  @override
  final TextEditingController _addressController = TextEditingController();
  @override
  final TextEditingController _phoneController = TextEditingController();
  @override
  final TextEditingController _notesController = TextEditingController();

  @override
  String? _selectedVehicle;
  String? _selectedVehicleType;
  String? _selectedCarName;
  String? _selectedCarModel;
  @override
  bool _isProcessingPayment = false;
  bool _orderCreationPending = false;
  String? _createdOrderId;
  int? _submittedPaymentMethod;

  @override
  void initState() {
    super.initState();
    _loadStoredUserData();
  }

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadStoredUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final vehicle = prefs.getString('selected_vehicle');
    final vehicleType = prefs.getString('selected_vehicle_type');
    final carName = prefs.getString('carName');
    final carModel = prefs.getString('carModel');
    final address =
        prefs.getString('selected_location') ??
        prefs.getString('selected_address') ??
        'Downtown Auto Care, Central Hub';
    final phone = prefs.getString('user_phone') ?? '+1 555-019-2834';

    setState(() {
      _selectedVehicle = vehicle ?? 'Standard Vehicle';
      _selectedVehicleType = vehicleType;
      _selectedCarName = carName;
      _selectedCarModel = carModel;
      _addressController.text = address;
      _phoneController.text = phone;
    });
  }

  @override
  double get _subtotal {
    if (widget.cartItems != null && widget.cartItems!.isNotEmpty) {
      return widget.cartItems!.fold<double>(
        0.0,
        (sum, item) => sum + item.totalPrice,
      );
    }
    return widget.service?.price ?? 0.0;
  }

  @override
  double get _deliveryFee {
    if (widget.cartItems != null && widget.cartItems!.isNotEmpty) {
      return (_subtotal > 0 && _subtotal < 100) ? 15.0 : 0.0;
    }
    return 0.0;
  }

  @override
  double get _grandTotal {
    if (widget.customTotal != null) return widget.customTotal!;
    return _subtotal + _deliveryFee;
  }

  @override
  List<OrderItemEntity> get _orderItems {
    if (widget.cartItems != null && widget.cartItems!.isNotEmpty) {
      return widget.cartItems!.map((item) => item.toOrderItemEntity()).toList();
    }
    if (widget.service != null) {
      return [
        OrderItemEntity(
          name: widget.service!.name,
          price: widget.service!.price,
          quantity: 1,
        ),
      ];
    }
    return [];
  }

  List<String> get _servicesIds {
    if (widget.cartItems != null && widget.cartItems!.isNotEmpty) {
      return widget.cartItems!
          .expand((item) => List.filled(item.quantity, item.service.id))
          .toList(growable: false);
    }
    if (widget.service != null) return [widget.service!.id];
    return [];
  }

  String get _orderTypeSummary {
    if (widget.cartItems != null && widget.cartItems!.isNotEmpty) {
      if (widget.cartItems!.length == 1) {
        return '${widget.cartItems!.first.service.name} (x${widget.cartItems!.first.quantity})';
      }
      return '${widget.cartItems!.first.service.name} +${widget.cartItems!.length - 1} more items';
    }
    return widget.service?.name ?? 'Car Service';
  }

  String _generateTransactionId() {
    final random = Random();
    final numPart = 10000000 + random.nextInt(90000000);
    return 'TXN-$numPart';
  }

  @override
  void _onConfirmPayment() {
    final orderId = _createdOrderId;
    if (orderId != null) {
      setState(() => _isProcessingPayment = true);
      context.read<PaymentCubit>().paymentIntent(orderId: orderId);
      return;
    }

    if (_selectedVehicleType == null || _selectedVehicleType!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select your vehicle type again before ordering.',
          ),
        ),
      );
      return;
    }

    if (_addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.tr('location_required')),
          backgroundColor: AppThemeDark.redColor,
        ),
      );
      return;
    }

    setState(() {
      _isProcessingPayment = true;
      _orderCreationPending = true;
      _submittedPaymentMethod = _selectedPaymentMethod;
    });

    final transactionId = _generateTransactionId();
    String paymentMethodName = 'Credit Card';
    String paymentStatus = 'Pending';

    if (_submittedPaymentMethod == 1) {
      paymentMethodName = 'Cash on Delivery';
      paymentStatus = 'Pending (Cash)';
    } else if (_submittedPaymentMethod == 2) {
      paymentMethodName = 'Digital Wallet';
    }

    // Trigger OrderCubit
    context.read<OrderCubit>().intend(
      event: AddOrderIntend(),
      price: _grandTotal,
      type: _orderTypeSummary,
      paymentMethod: paymentMethodName,
      paymentStatus: paymentStatus,
      transactionId: transactionId,
      vehicle: _selectedVehicle ?? 'Car',
      vehicleType: _selectedVehicleType,
      carName: _selectedCarName,
      carModel: _selectedCarModel,
      address: _addressController.text.trim(),
      phone: _phoneController.text.trim(),
      notes: _notesController.text.trim(),
      items: _orderItems,
      servicesIds: _servicesIds,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<OrderCubit, OrderCubitStates>(listener: _handleOrderState),
        BlocListener<PaymentCubit, PaymentCubitStates>(
          listener: _handlePaymentState,
        ),
      ],
      child: Scaffold(
        backgroundColor: AppThemeDark.primaryColor,
        appBar: AppBar(
          backgroundColor: AppThemeDark.primaryColor,
          elevation: 0,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: AppThemeDark.textColor),
            onPressed: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                Navigator.pushReplacementNamed(context, '/customer');
              }
            },
          ),
          title: Text(
            context.tr('checkout_and_payment'),
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Order Summary Card
                Text(
                  context.tr('order_summary'),
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                _buildOrderSummaryCard(context),
                const SizedBox(height: 24),

                // Delivery / Service Location & Contact Form
                Text(
                  context.tr('delivery_address'),
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                _buildDeliveryAndContactCard(context),
                const SizedBox(height: 24),

                // Payment Method Selector
                Text(
                  context.tr('payment_method'),
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 14),
                _buildPaymentMethodOptions(context),
                const SizedBox(height: 20),

                if (_selectedPaymentMethod == 1) ...[
                  _buildCashInstructions(context),
                  const SizedBox(height: 24),
                ] else ...[
                  _buildHostedCheckoutInstructions(context),
                  const SizedBox(height: 24),
                ],

                // Confirm / Pay Button
                _buildConfirmButton(context),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleOrderState(BuildContext context, OrderCubitStates state) {
    if (state is AddOrderSuccessState) {
      if (!_orderCreationPending) return;
      _orderCreationPending = false;

      if (widget.cartItems != null && widget.cartItems!.isNotEmpty) {
        context.read<CartCubit>().clearCart();
      }

      if (_submittedPaymentMethod == 1) {
        setState(() => _isProcessingPayment = false);
        _showOrderPlaced(state.order.id);
        Navigator.pushNamedAndRemoveUntil(
          context,
          '/customer',
          (route) => false,
        );
        return;
      }

      if (state.order.id.isEmpty) {
        setState(() => _isProcessingPayment = false);
        _showError('Order was created, but its ID is missing.');
        return;
      }

      _createdOrderId = state.order.id;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Order created. Starting secure checkout...'),
        ),
      );
      context.read<PaymentCubit>().paymentIntent(orderId: state.order.id);
    } else if (state is OrderErrorState && _orderCreationPending) {
      _orderCreationPending = false;
      setState(() => _isProcessingPayment = false);
      _showError(state.message);
    }
  }

  void _handlePaymentState(BuildContext context, PaymentCubitStates state) {
    if (state is PaymentSessionCreated && state.orderId == _createdOrderId) {
      _openCheckout(state.payment.checkoutUrl);
    } else if (state is PaymentSessionFailed &&
        state.orderId == _createdOrderId) {
      setState(() => _isProcessingPayment = false);
      _showError(state.message);
    }
  }

  Future<void> _openCheckout(String checkoutUrl) async {
    final trimmedUrl = checkoutUrl.trim();
    final uri = Uri.tryParse(trimmedUrl);
    if (trimmedUrl.isEmpty) {
      setState(() => _isProcessingPayment = false);
      _showError(
        'Payment session was created, but the API response had no checkoutUrl. '
        'Check the payment API response field name.',
      );
      return;
    }

    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      setState(() => _isProcessingPayment = false);
      _showError(
        'Payment API returned an invalid checkout URL. Expected a complete HTTPS URL.',
      );
      return;
    }

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!mounted) return;
      setState(() => _isProcessingPayment = false);
      if (launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Checkout opened. Return here when you finish.'),
          ),
        );
      } else {
        _showError('Could not open the checkout page. Tap Pay Now to retry.');
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _isProcessingPayment = false);
      _showError('Could not open checkout: $error');
    }
  }

  void _showOrderPlaced(String orderId) {
    final shortId = orderId.isNotEmpty
        ? (orderId.length > 8 ? orderId.substring(0, 8) : orderId)
        : 'OK';
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(
              child: Text('${context.tr('order_placed_success')} (#$shortId)'),
            ),
          ],
        ),
        backgroundColor: AppThemeDark.greenColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppThemeDark.redColor),
    );
  }
}
