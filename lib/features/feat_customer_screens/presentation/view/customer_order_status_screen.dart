import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit_states.dart';

class CustomerOrderStatusScreen extends StatefulWidget {
  const CustomerOrderStatusScreen({super.key});

  @override
  State<CustomerOrderStatusScreen> createState() =>
      _CustomerOrderStatusScreenState();
}

class _CustomerOrderStatusScreenState extends State<CustomerOrderStatusScreen> {
  List<OrderEntity> customerOrders = [];
  @override
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<OrderCubit>().intend(event: GetOrdersByCustomerIntend());
    });
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return const Color(0xFFFFA500);
      case 'in_progress':
        return AppThemeDark.focusAndButtonColor;
      case 'completed':
        return AppThemeDark.greenColor;
      default:
        return Colors.grey;
    }
  }

  IconData getStatusIcon(String status) {
    switch (status) {
      case 'pending':
        return Icons.schedule;
      case 'in_progress':
        return Icons.directions_car;
      case 'completed':
        return Icons.check_circle;
      default:
        return Icons.info;
    }
  }

  String getStatusMessage(String status) {
    switch (status) {
      case 'pending':
        return 'Waiting for admin assignment';
      case 'in_progress':
        return 'Your technician is working on it';
      case 'completed':
        return 'Service completed successfully';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OrderCubit, OrderCubitStates>(
      builder: (BuildContext context, OrderCubitStates state) {
        if (state is OrderLoadingState) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is OrderErrorState) {
          return Center(
            child: Text(
              'Error: ${state.message}',
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: context.fontMedium,
              ),
            ),
          );
        } else if (state is GetOrdersByCustomerSuccessState) {
          customerOrders = state.orders;
          print('customer orders: ${customerOrders.length}');
          return Scaffold(
            backgroundColor: AppThemeDark.primaryColor,
            appBar: AppBar(
              backgroundColor: AppThemeDark.primaryColor,
              elevation: 3,
              title: Text(
                'Order Status',
                style: TextStyle(
                  color: AppThemeDark.textColor,
                  fontSize: context.fontLarge,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            body: customerOrders.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_bag_outlined,
                          size: 80,
                          color: Colors.grey,
                        ),
                        SizedBox(height: context.paddingMedium),
                        Text(
                          'No Orders Yet',
                          style: TextStyle(
                            color: AppThemeDark.textColor,
                            fontSize: context.fontLarge,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: context.paddingSmall),
                        Text(
                          'You haven\'t placed any orders yet.',
                          style: TextStyle(
                            color: AppThemeDark.textColor,
                            fontSize: context.fontSmall,
                          ),
                        ),
                      ],
                    ),
                  )
                : SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.all(context.paddingMedium),
                      child: Column(
                        children: List.generate(
                          customerOrders.length,
                          (index) =>
                              _buildOrderCard(context, customerOrders[index]),
                        ),
                      ),
                    ),
                  ),
          );
        } else {
          return const Center(child: Text('No orders available.'));
        }
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderEntity order) {
    return GestureDetector(
      onTap: () {
        _showOrderDetailsSheet(context, order);
      },
      child: Container(
        margin: EdgeInsets.only(bottom: context.paddingMedium),
        padding: EdgeInsets.all(context.paddingMedium),
        decoration: BoxDecoration(
          color: AppThemeDark.itemColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF2A2A4A), width: 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${order.id.substring(0, 8)}...',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: context.fontMedium,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: context.paddingSmall / 2),
                      Text(
                        order.type,
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: context.fontSmall,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: context.paddingSmall,
                    vertical: context.paddingSmall / 2,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusColor(order.status),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    order.status,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: context.fontSmall,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: context.paddingMedium),
            // Status Progress
            Container(
              padding: EdgeInsets.all(context.paddingSmall),
              decoration: BoxDecoration(
                color: const Color(0xFF0A0A18),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFF2A2A4A)),
              ),
              child: Row(
                children: [
                  Icon(
                    getStatusIcon(order.status),
                    color: getStatusColor(order.status),
                    size: 24,
                  ),
                  SizedBox(width: context.paddingSmall),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.status,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: context.fontSmall,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          getStatusMessage(order.status),
                          style: TextStyle(
                            color: AppThemeDark.textColor,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: context.paddingMedium),
            // Price فقط
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Price',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: context.fontSmall,
                  ),
                ),
                SizedBox(height: context.paddingSmall / 2),
                Text(
                  '\$${order.totalAmount.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppThemeDark.focusAndButtonColor,
                    fontSize: context.fontMedium,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showOrderDetailsSheet(BuildContext context, OrderEntity order) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppThemeDark.secondaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.all(context.paddingMedium),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                SizedBox(height: context.paddingMedium),
                Text(
                  'Order Details',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.fontMedium,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: context.paddingMedium),
                _buildDetailRow(
                  context,
                  'Order ID',
                  '${order.id.substring(0, 8)}...',
                ),
                _buildDetailRow(context, 'Service', order.type),
                _buildDetailRow(context, 'Status', order.status),
                _buildDetailRow(
                  context,
                  'Price',
                  '\$${order.totalAmount.toStringAsFixed(2)}',
                ),
                SizedBox(height: context.paddingMedium),
                if (order.status != 'completed')
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(context.paddingSmall),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0A0A18),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFF2A2A4A)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'What\'s Next?',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: context.fontSmall,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: context.paddingSmall),
                        Text(
                          order.status == 'pending'
                              ? '⏳ Admin will assign a technician soon'
                              : '👨‍🔧 Technician is currently working on your order',
                          style: TextStyle(
                            color: Colors.grey,
                            fontSize: context.fontSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: context.paddingSmall),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: context.fontSmall,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: context.fontSmall,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
