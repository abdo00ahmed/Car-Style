import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/widgets/customer_order_card.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit_states.dart';
import 'package:motory_project/features/feat_payment/presentation/view_model/payment_cubit.dart';
import 'package:motory_project/features/feat_payment/presentation/view_model/payment_cubit_states.dart';

class CustomerOrderStatusScreen extends StatefulWidget {
  const CustomerOrderStatusScreen({super.key});

  @override
  State<CustomerOrderStatusScreen> createState() =>
      _CustomerOrderStatusScreenState();
}

class _CustomerOrderStatusScreenState extends State<CustomerOrderStatusScreen> {
  List<OrderEntity> _customerOrders = [];
  final Map<String, RefundRequestStatus> _refundRequestStatuses = {};

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<OrderCubit>().intend(event: GetOrdersByCustomerIntend());
    });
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

  String _getStatusLabel(BuildContext context, String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return context.tr('status_pending');
      case 'in_progress':
        return context.tr('status_in_progress');
      case 'completed':
        return context.tr('status_completed');
      default:
        return status;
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
          context.tr('my_orders'),
          style: TextStyle(
            color: AppThemeDark.textColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<OrderCubit>().intend(
                event: GetOrdersByCustomerIntend(),
              );
            },
          ),
        ],
      ),
      body: BlocListener<PaymentCubit, PaymentCubitStates>(
        listener: (context, state) {
          if (state is RefundRequestSuccess) {
            setState(() {
              _refundRequestStatuses[state.request.orderId] =
                  RefundRequestStatus.processing;
            });
            showRefundRequestSubmittedDialog(context);
          } else if (state is RefundRequestFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        child: BlocBuilder<OrderCubit, OrderCubitStates>(
          builder: (BuildContext context, OrderCubitStates state) {
            if (state is OrderLoadingState && _customerOrders.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state is OrderErrorState && _customerOrders.isEmpty) {
              return Center(
                child: Text(
                  'Error: ${state.message}',
                  style: TextStyle(color: AppThemeDark.textColor),
                ),
              );
            }
            if (state is GetOrdersByCustomerSuccessState) {
              _customerOrders = state.orders;
            }

            if (_customerOrders.isEmpty) {
              return _buildEmptyOrdersState(context);
            }

            return RefreshIndicator(
              onRefresh: () async {
                context.read<OrderCubit>().intend(
                  event: GetOrdersByCustomerIntend(),
                );
              },
              child: BlocBuilder<PaymentCubit, PaymentCubitStates>(
                builder: (context, paymentState) {
                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _customerOrders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      return _buildOrderCard(
                        context,
                        _customerOrders[index],
                        paymentState,
                      );
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildEmptyOrdersState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppThemeDark.itemColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.shopping_bag_outlined,
                size: 72,
                color: AppThemeDark.focusAndButtonColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              context.tr('no_orders_yet'),
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('no_orders_subtitle'),
              style: TextStyle(
                color: AppThemeDark.textColor.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(
    BuildContext context,
    OrderEntity order,
    PaymentCubitStates paymentState,
  ) {
    final requestLoading =
        paymentState is RefundRequestLoading &&
        paymentState.orderId == order.id;
    final requestSucceeded =
        paymentState is RefundRequestSuccess &&
        paymentState.request.orderId == order.id;

    return CustomerOrderCard(
      order: order,
      statusColor: _getStatusColor(order.status),
      statusLabel: _getStatusLabel(context, order.status),
      refundStatus: requestSucceeded
          ? RefundRequestStatus.processing
          : _getRefundRequestStatus(order),
      isRefundRequestLoading: requestLoading,
      onTap: () => _showOrderDetailsSheet(context, order),
      onRefundRequest: () {
        context.read<PaymentCubit>().intent(
          intent: RefundRequestIntent(),
          orderId: order.id,
        );
      },
    );
  }

  RefundRequestStatus _getRefundRequestStatus(OrderEntity order) {
    switch (order.refundStatus?.trim().toLowerCase()) {
      case 'requested':
      case 'refund_requested':
      case 'under_review':
      case 'refund_under_review':
      case 'refund is under review':
      case 'processing':
      case 'review_required':
        return RefundRequestStatus.processing;
      case 'approved':
      case 'refunded':
        return RefundRequestStatus.approved;
      case 'declined':
      case 'rejected':
        return RefundRequestStatus.rejected;
    }

    final paymentStatus = order.paymentStatus.toLowerCase();
    if (paymentStatus.contains('refund')) {
      if (paymentStatus.contains('reject') ||
          paymentStatus.contains('declin') ||
          paymentStatus.contains('deny') ||
          paymentStatus.contains('fail')) {
        return RefundRequestStatus.rejected;
      }
      if (paymentStatus.contains('complete') ||
          paymentStatus.contains('success') ||
          paymentStatus.contains('approv') ||
          paymentStatus.contains('refunded')) {
        return RefundRequestStatus.approved;
      }
      return RefundRequestStatus.processing;
    }
    return _refundRequestStatuses[order.id] ?? RefundRequestStatus.none;
  }

  void _showOrderDetailsSheet(BuildContext context, OrderEntity order) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppThemeDark.primaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppThemeDark.textColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    context.tr('order_details'),
                    style: TextStyle(
                      color: AppThemeDark.textColor,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _getStatusColor(order.status).withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      _getStatusLabel(context, order.status),
                      style: TextStyle(
                        color: _getStatusColor(order.status),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),

              // Details Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppThemeDark.itemColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _buildRow(
                      context.tr('order_id'),
                      order.id.length > 8 ? order.id.substring(0, 8) : order.id,
                    ),
                    if (order.transactionId.isNotEmpty)
                      _buildRow(
                        context.tr('transaction_id'),
                        order.transactionId,
                      ),
                    _buildRow('Service', order.type),
                    _buildRow(
                      context.tr('payment_status'),
                      order.paymentStatus,
                    ),
                    _buildRow(
                      context.tr('payment_method'),
                      order.paymentMethod,
                    ),
                    if (order.vehicle.isNotEmpty)
                      _buildRow(context.tr('vehicle_details'), order.vehicle),
                    if (order.address.isNotEmpty)
                      _buildRow(context.tr('delivery_address'), order.address),
                    _buildRow(
                      context.tr('price'),
                      '\$${order.totalAmount.toStringAsFixed(2)}',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              // Items breakdown if available
              if (order.items.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppThemeDark.itemColor,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('ordered_items'),
                        style: TextStyle(
                          color: AppThemeDark.focusAndButtonColor,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...order.items.map(
                        (it) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${it.name} (x${it.quantity})',
                                style: TextStyle(
                                  color: AppThemeDark.textColor,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '\$${it.totalPrice.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: AppThemeDark.textColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // Next Steps Box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppThemeDark.itemColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppThemeDark.focusAndButtonColor.withOpacity(0.3),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('next_steps'),
                      style: TextStyle(
                        color: AppThemeDark.focusAndButtonColor,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      order.status == 'pending'
                          ? context.tr('next_pending_msg')
                          : order.status == 'in_progress'
                          ? context.tr('next_progress_msg')
                          : context.tr('next_completed_msg'),
                      style: TextStyle(
                        color: AppThemeDark.textColor.withOpacity(0.8),
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }

  Widget _buildRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppThemeDark.textColor.withOpacity(0.6),
              fontSize: 13,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
