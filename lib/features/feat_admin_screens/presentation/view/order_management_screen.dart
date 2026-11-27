import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/core/widgets/premium_confirmation_dialog.dart';
import 'package:motory_project/features/feat_admin_screens/data/api/admin_refund_decision_api.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/order_management/order_management_filters.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/order_management/order_management_summary.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/order_management/order_transaction_details_sheet.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/order_management/order_transactions_list.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit_states.dart';

class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  static const _filterOptions = [
    'All',
    'pending',
    'in_progress',
    'completed',
    'Paid',
    'Cash',
    'refund_requests',
  ];

  String _selectedFilter = 'All';
  String _searchQuery = '';
  List<OrderEntity> _allOrders = [];
  String? _processingRefundOrderId;
  String? _processingRefundAction;
  final AdminRefundDecisionApi _refundDecisionApi = AdminRefundDecisionApi();

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  void _loadOrders() {
    context.read<OrderCubit>().intend(event: GetAllOrdersIntend());
  }

  List<OrderEntity> get _filteredOrders {
    final query = _searchQuery.toLowerCase();
    final matchingOrders = _allOrders.where((order) {
      final matchesSearch =
          query.isEmpty ||
          order.id.toLowerCase().contains(query) ||
          order.transactionId.toLowerCase().contains(query) ||
          order.customer.toLowerCase().contains(query) ||
          order.type.toLowerCase().contains(query) ||
          order.phone.toLowerCase().contains(query);
      if (!matchesSearch) return false;

      switch (_selectedFilter) {
        case 'All':
          return true;
        case 'Paid':
          return _isPaid(order);
        case 'Cash':
          return order.paymentMethod.toLowerCase().contains('cash') ||
              order.paymentStatus.toLowerCase().contains('cash');
        case 'refund_requests':
          return order.isRefundRequestPending;
        default:
          return order.status == _selectedFilter;
      }
    });

    return matchingOrders.toList();
  }

  double get _totalRevenue =>
      _allOrders.fold(0, (total, order) => total + order.totalAmount);

  double get _paidRevenue => _allOrders
      .where(_isPaid)
      .fold(0, (total, order) => total + order.totalAmount);

  bool _isPaid(OrderEntity order) {
    final paymentStatus = order.paymentStatus.toLowerCase();
    return paymentStatus.contains('paid') && !paymentStatus.contains('pending');
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return AppThemeDark.greenColor;
      case 'in_progress':
        return AppThemeDark.focusAndButtonColor;
      case 'pending':
        return const Color(0xFFFFA500);
      default:
        return Colors.grey;
    }
  }

  Color _getPaymentStatusColor(String status) {
    final normalizedStatus = status.toLowerCase();
    if (normalizedStatus.contains('paid') &&
        !normalizedStatus.contains('pending')) {
      return AppThemeDark.greenColor;
    }
    return const Color(0xFFFFA500);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderCubit, OrderCubitStates>(
      listener: _handleOrderState,
      builder: (context, state) {
        if (state is GetAllOrdersSuccessState) {
          _allOrders = state.orders;
        }

        return Scaffold(
          backgroundColor: AppThemeDark.primaryColor,
          appBar: _buildAppBar(context),
          body: state is OrderLoadingState && _allOrders.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : _buildContent(context, state),
        );
      },
    );
  }

  void _handleOrderState(BuildContext context, OrderCubitStates state) {
    if (state is UpdateMechanicSuccessState) {
      _loadOrders();
      _showMessage(context, context.tr('technician_assigned_success'));
    } else if (state is UpdateOrderSuccessState) {
      _loadOrders();
      _showMessage(context, 'Order status updated successfully');
    } else if (state is OrderErrorState) {
      _showMessage(context, state.message, isError: true);
    }
  }

  Future<void> _decideRefund(OrderEntity order, {required bool accept}) async {
    final confirmed = await showPremiumConfirmationDialog(
      context: context,
      title: accept
          ? context.localizedText(
              english: 'Issue this refund?',
              arabic: 'تنفيذ عملية الاسترداد؟',
            )
          : context.localizedText(
              english: 'Decline refund request?',
              arabic: 'رفض طلب الاسترداد؟',
            ),
      message: accept
          ? context.localizedText(
              english:
                  'A refund of \$${order.totalAmount.toStringAsFixed(2)} will be sent to the original payment method. This action cannot be undone.',
              arabic:
                  'سيتم رد مبلغ ${order.totalAmount.toStringAsFixed(2)} إلى وسيلة الدفع الأصلية. لا يمكن التراجع عن هذا الإجراء.',
            )
          : context.localizedText(
              english:
                  'This request will be marked as declined, and the customer will see the updated status.',
              arabic:
                  'سيتم رفض هذا الطلب وسيتمكن العميل من رؤية الحالة المحدثة.',
            ),
      confirmLabel: accept
          ? context.localizedText(
              english: 'Issue refund',
              arabic: 'تنفيذ الاسترداد',
            )
          : context.localizedText(
              english: 'Decline request',
              arabic: 'رفض الطلب',
            ),
      cancelLabel: context.tr('cancel'),
      icon: accept ? Icons.currency_exchange : Icons.money_off_csred_outlined,
      accentColor: accept ? AppThemeDark.greenColor : AppThemeDark.redColor,
    );
    if (confirmed != true || !mounted || _processingRefundOrderId != null) {
      return;
    }

    setState(() {
      _processingRefundOrderId = order.id;
      _processingRefundAction = accept ? 'accept' : 'decline';
    });
    try {
      if (accept) {
        await _refundDecisionApi.acceptRefund(orderId: order.id);
      } else {
        await _refundDecisionApi.declineRefund(orderId: order.id);
      }
      if (!mounted) return;
      _loadOrders();
      _showMessage(
        context,
        context.tr(
          accept ? 'refund_accepted_success' : 'refund_declined_success',
        ),
      );
    } catch (error) {
      if (!mounted) return;
      _loadOrders();
      _showMessage(context, error.toString(), isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _processingRefundOrderId = null;
          _processingRefundAction = null;
        });
      }
    }
  }

  void _showMessage(
    BuildContext context,
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError
            ? AppThemeDark.redColor
            : AppThemeDark.greenColor,
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppThemeDark.primaryColor,
      elevation: 0,
      title: Text(
        context.tr('transactions_management'),
        style: TextStyle(
          color: AppThemeDark.textColor,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: _loadOrders),
      ],
    );
  }

  Widget _buildContent(BuildContext context, OrderCubitStates state) {
    if (state is OrderErrorState && _allOrders.isEmpty) {
      return Center(
        child: Text(
          'Error: ${state.message}',
          style: TextStyle(color: AppThemeDark.textColor),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrderManagementSummary(
            totalRevenue: _totalRevenue,
            paidRevenue: _paidRevenue,
          ),
          const SizedBox(height: 16),
          OrderManagementFilters(
            filterOptions: _filterOptions,
            selectedFilter: _selectedFilter,
            refundRequestCount: _allOrders
                .where((order) => order.isRefundRequestPending)
                .length,
            onSearchChanged: (value) {
              setState(() => _searchQuery = value);
            },
            onFilterSelected: (filter) {
              setState(() => _selectedFilter = filter);
            },
          ),
          const SizedBox(height: 16),
          OrderTransactionsList(
            orders: _filteredOrders,
            onAcceptRefund: (order) => _decideRefund(order, accept: true),
            onDeclineRefund: (order) => _decideRefund(order, accept: false),
            processingRefundOrderId: _processingRefundOrderId,
            processingRefundAction: _processingRefundAction,
            onOrderTap: (order) => showOrderTransactionDetailsSheet(
              context,
              order: order,
              getStatusColor: _getStatusColor,
              getPaymentStatusColor: _getPaymentStatusColor,
            ),
            getStatusColor: _getStatusColor,
            getPaymentStatusColor: _getPaymentStatusColor,
          ),
        ],
      ),
    );
  }
}
