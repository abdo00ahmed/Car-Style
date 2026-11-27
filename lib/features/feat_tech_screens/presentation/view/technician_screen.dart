import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/personal_information_screen.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit_states.dart';

class TechnicianScreen extends StatefulWidget {
  const TechnicianScreen({super.key});

  @override
  State<TechnicianScreen> createState() => _TechnicianScreenState();
}

class _TechnicianScreenState extends State<TechnicianScreen> {
  List<OrderEntity> _assignedOrders = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<OrderCubit>().intend(event: GetOrdersByMechanicianIntend());
    });
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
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
    return BlocConsumer<OrderCubit, OrderCubitStates>(
      listener: (context, state) {
        if (state is UpdateOrderSuccessState) {
          context.read<OrderCubit>().intend(
            event: GetOrdersByMechanicianIntend(),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Order status updated to ${_getStatusLabel(context, state.order.status)}',
              ),
              backgroundColor: AppThemeDark.focusAndButtonColor,
            ),
          );
        }
        if (state is OrderErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        if (state is GetOrdersByMechanicianSuccessState) {
          _assignedOrders = state.orders
              .where((order) => order.status != 'completed')
              .toList();
        }

        final body = _selectedIndex == 0
            ? (state is OrderLoadingState && _assignedOrders.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : _assignedOrders.isEmpty
                  ? _buildEmptyState(context)
                  : RefreshIndicator(
                      onRefresh: () async {
                        context.read<OrderCubit>().intend(
                          event: GetOrdersByMechanicianIntend(),
                        );
                      },
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _assignedOrders.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 14),
                        itemBuilder: (context, index) {
                          return _buildOrderCard(
                            context,
                            _assignedOrders[index],
                          );
                        },
                      ),
                    ))
            : const PersonalInformationScreen();

        return Scaffold(
          backgroundColor: AppThemeDark.primaryColor,
          appBar: _selectedIndex == 0
              ? AppBar(
                  backgroundColor: AppThemeDark.primaryColor,
                  elevation: 0,
                  title: Text(
                    context.tr('assigned_orders'),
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
                          event: GetOrdersByMechanicianIntend(),
                        );
                      },
                    ),
                  ],
                )
              : null,
          body: body,
          bottomNavigationBar: BottomNavigationBar(
            backgroundColor: AppThemeDark.primaryColor,
            selectedItemColor: AppThemeDark.focusAndButtonColor,
            unselectedItemColor: AppThemeDark.textColor.withOpacity(0.5),
            currentIndex: _selectedIndex,
            onTap: (index) => setState(() => _selectedIndex = index),
            items: [
              BottomNavigationBarItem(
                icon: const Icon(Icons.build),
                label: context.tr('nav_orders'),
              ),
              BottomNavigationBarItem(
                icon: const Icon(Icons.person),
                label: context.tr('nav_profile'),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppThemeDark.greenColor.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.check_circle_outline,
                size: 72,
                color: AppThemeDark.greenColor,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              context.tr('no_assigned_orders'),
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('no_assigned_orders_subtitle'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppThemeDark.textColor.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              context.tr('come_back_soon'),
              style: TextStyle(
                color: AppThemeDark.textColor.withOpacity(0.5),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderEntity order) {
    final statusColor = _getStatusColor(order.status);
    final isCash =
        order.paymentMethod.toLowerCase().contains('cash') ||
        order.paymentStatus.toLowerCase().contains('pending');

    return Container(
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppThemeDark.textColor.withOpacity(0.06)),
      ),
      child: Column(
        children: [
          // Header info
          InkWell(
            onTap: () => _showOrderDetailsSheet(context, order),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '#${order.id.length > 8 ? order.id.substring(0, 8).toUpperCase() : order.id.toUpperCase()}',
                        style: TextStyle(
                          color: AppThemeDark.textColor.withOpacity(0.5),
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: statusColor),
                        ),
                        child: Text(
                          _getStatusLabel(context, order.status),
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    order.type,
                    style: TextStyle(
                      color: AppThemeDark.textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Vehicle & Customer Quick Row
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppThemeDark.primaryColor,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.directions_car,
                          color: AppThemeDark.focusAndButtonColor,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            order.vehicle.isNotEmpty
                                ? order.vehicle
                                : 'Vehicle details unspecified',
                            style: TextStyle(
                              color: AppThemeDark.textColor,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '\$${order.totalAmount.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: AppThemeDark.focusAndButtonColor,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Customer & Location
                  Row(
                    children: [
                      Icon(
                        Icons.person_outline,
                        size: 16,
                        color: AppThemeDark.textColor.withOpacity(0.5),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        order.customer.isNotEmpty ? order.customer : 'Customer',
                        style: TextStyle(
                          color: AppThemeDark.textColor.withOpacity(0.8),
                          fontSize: 13,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Tap for full details ›',
                        style: TextStyle(
                          color: AppThemeDark.focusAndButtonColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // Cash Alert Banner if applicable
          if (isCash)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: const Color(0xFFFFA500).withOpacity(0.15),
              child: Row(
                children: [
                  const Icon(
                    Icons.payments,
                    color: Color(0xFFFFA500),
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${context.tr('collect_cash_alert')} \$${order.totalAmount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFFFFA500),
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                if (order.status == 'pending') ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppThemeDark.focusAndButtonColor,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        context.read<OrderCubit>().intend(
                          event: UpdateOrderIntend(),
                          orderId: order.id,
                          newStatus: 'in_progress',
                        );
                      },
                      icon: const Icon(
                        Icons.play_arrow,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: Text(
                        context.tr('mark_in_progress'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ] else if (order.status == 'in_progress') ...[
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppThemeDark.greenColor,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        context.read<OrderCubit>().intend(
                          event: UpdateOrderIntend(),
                          orderId: order.id,
                          newStatus: 'completed',
                        );
                      },
                      icon: const Icon(
                        Icons.check,
                        color: Colors.white,
                        size: 18,
                      ),
                      label: Text(
                        context.tr('mark_completed'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showOrderDetailsSheet(BuildContext context, OrderEntity order) {
    final isCash =
        order.paymentMethod.toLowerCase().contains('cash') ||
        order.paymentStatus.toLowerCase().contains('pending');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppThemeDark.primaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.5,
          builder: (_, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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

                  // Title & Status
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
                          color: _getStatusColor(
                            order.status,
                          ).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _getStatusLabel(context, order.status),
                          style: TextStyle(
                            color: _getStatusColor(order.status),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Payment & Cash Alert Box
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: isCash
                          ? const Color(0xFFFFA500).withOpacity(0.12)
                          : AppThemeDark.greenColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isCash
                            ? const Color(0xFFFFA500)
                            : AppThemeDark.greenColor,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isCash ? Icons.warning_amber_rounded : Icons.verified,
                          color: isCash
                              ? const Color(0xFFFFA500)
                              : AppThemeDark.greenColor,
                          size: 26,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            isCash
                                ? '${context.tr('collect_cash_alert')} \$${order.totalAmount.toStringAsFixed(2)}'
                                : context.tr('prepaid_alert'),
                            style: TextStyle(
                              color: isCash
                                  ? const Color(0xFFFFA500)
                                  : AppThemeDark.greenColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Customer Contact & Location
                  _buildSectionBox(
                    title: context.tr('customer_info'),
                    children: [
                      _buildDetailRow(context.tr('customer'), order.customer),
                      _buildDetailRow(
                        context.tr('customer_phone'),
                        order.phone.isNotEmpty ? order.phone : 'Not provided',
                      ),
                      _buildDetailRow(context.tr('email_address'), order.email),
                      _buildDetailRow(
                        context.tr('service_location'),
                        order.address.isNotEmpty ? order.address : 'Workshop',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Vehicle Details
                  _buildSectionBox(
                    title: context.tr('vehicle_details'),
                    children: [
                      _buildDetailRow(
                        'Target Car Model',
                        order.vehicle.isNotEmpty
                            ? order.vehicle
                            : 'Not selected',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Ordered Items & Services List
                  _buildSectionBox(
                    title: context.tr('ordered_items'),
                    children: [
                      if (order.items.isNotEmpty)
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
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                order.type,
                                style: TextStyle(
                                  color: AppThemeDark.textColor,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                '\$${order.totalAmount.toStringAsFixed(2)}',
                                style: TextStyle(
                                  color: AppThemeDark.textColor,
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      const Divider(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            context.tr('total'),
                            style: TextStyle(
                              color: AppThemeDark.textColor,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '\$${order.totalAmount.toStringAsFixed(2)}',
                            style: TextStyle(
                              color: AppThemeDark.focusAndButtonColor,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Customer Notes / Symptoms
                  if (order.notes.isNotEmpty) ...[
                    _buildSectionBox(
                      title: 'Customer Notes & Issue Description',
                      children: [
                        Text(
                          order.notes,
                          style: TextStyle(
                            color: AppThemeDark.textColor.withOpacity(0.85),
                            fontSize: 13,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Action Buttons in sheet
                  Row(
                    children: [
                      if (order.status == 'pending')
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppThemeDark.focusAndButtonColor,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(ctx);
                              context.read<OrderCubit>().intend(
                                event: UpdateOrderIntend(),
                                orderId: order.id,
                                newStatus: 'in_progress',
                              );
                            },
                            child: Text(
                              context.tr('mark_in_progress'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      if (order.status == 'in_progress')
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppThemeDark.greenColor,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(ctx);
                              context.read<OrderCubit>().intend(
                                event: UpdateOrderIntend(),
                                orderId: order.id,
                                newStatus: 'completed',
                              );
                            },
                            child: Text(
                              context.tr('mark_completed'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSectionBox({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppThemeDark.textColor.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: AppThemeDark.focusAndButtonColor,
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppThemeDark.textColor.withOpacity(0.6),
              fontSize: 12,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: 12,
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
