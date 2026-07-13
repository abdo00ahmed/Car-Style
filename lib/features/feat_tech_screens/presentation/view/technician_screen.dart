import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view/personal_information_screen.dart';
import 'package:motory_project/core/theme/theme_cubit.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit_states.dart';

class TechnicianScreen extends StatefulWidget {
  const TechnicianScreen({super.key});

  @override
  State<TechnicianScreen> createState() => _TechnicianScreenState();
}

class _TechnicianScreenState extends State<TechnicianScreen> {
  List<OrderEntity> assignedOrders = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<OrderCubit>().intend(event: GetOrdersByMechanicianIntend());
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

  String getStatusLabel(String status) {
    switch (status) {
      case 'pending':
        return 'Pending';
      case 'in_progress':
        return 'In Progress';
      case 'completed':
        return 'Completed';
      default:
        return status;
    }
  }

  List<String> getNextStatuses(String currentStatus) {
    if (currentStatus == 'pending') {
      return ['in_progress', 'completed'];
    } else if (currentStatus == 'in_progress') {
      return ['completed'];
    }
    return [];
  }

  String shortId(String id) {
    if (id.length <= 8) return id;
    return '${id.substring(0, 8)}...';
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderCubit, OrderCubitStates>(
      listener: (context, state) {
        if (state is UpdateOrderSuccessState) {
          // نرجع نجيب الـ orders المحدثة بتاعت الميكانيكي
          context.read<OrderCubit>().intend(
            event: GetOrdersByMechanicianIntend(),
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Order status updated to ${getStatusLabel(state.order.status)}',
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
          assignedOrders = state.orders
              .where((order) => order.status != 'completed')
              .toList();
        }

        // when technician tab is selected show assigned orders, otherwise show personal info
        final body = _selectedIndex == 0
            ? (state is OrderLoadingState && assignedOrders.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : assignedOrders.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            size: 80,
                            color: AppThemeDark.greenColor,
                          ),
                          SizedBox(height: context.paddingMedium),
                          Text(
                            'Great Job! 🎉',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: context.fontLarge,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: context.paddingSmall),
                          Text(
                            'You have completed all your orders for now.',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: context.fontMedium,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(height: context.paddingSmall),
                          Text(
                            'Come back soon!',
                            style: TextStyle(
                              color: Colors.grey,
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
                            assignedOrders.length,
                            (index) =>
                                _buildOrderCard(context, assignedOrders[index]),
                          ),
                        ),
                      ),
                    ))
            : const PersonalInformationScreen();

        return Scaffold(
          backgroundColor: AppThemeDark.primaryColor,
          appBar: AppBar(
            backgroundColor: AppThemeDark.secondaryColor,
            elevation: 0,
            title: Text(
              _selectedIndex == 0 ? 'My Assigned Orders' : 'Profile',
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: context.fontLarge,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: body,
          bottomNavigationBar: BlocBuilder<ThemeCubit, bool>(
            builder: (context, value) {
              return BottomNavigationBar(
                backgroundColor: AppThemeDark.primaryColor,
                selectedItemColor: AppThemeDark.pink,
                unselectedItemColor: Colors.grey,
                currentIndex: _selectedIndex,
                onTap: (index) {
                  setState(() => _selectedIndex = index);
                },
                items: const [
                  BottomNavigationBarItem(
                    icon: Icon(Icons.build),
                    label: 'Orders',
                  ),
                  BottomNavigationBarItem(
                    icon: Icon(Icons.person),
                    label: 'Profile',
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderEntity order) {
    final nextStatuses = getNextStatuses(order.status);

    return Container(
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
          // Order ID and Status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Order #${shortId(order.id)}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: context.fontMedium,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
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
                  getStatusLabel(order.status),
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
          _buildInfoRow(context, 'Customer:', order.customer),
          SizedBox(height: context.paddingSmall),
          _buildInfoRow(context, 'Service:', order.type),
          SizedBox(height: context.paddingMedium),
          // Status Change Buttons
          if (nextStatuses.isNotEmpty)
            Row(
              children: List.generate(
                nextStatuses.length,
                (statusIndex) => Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(
                      right: statusIndex < nextStatuses.length - 1
                          ? context.paddingSmall
                          : 0,
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            nextStatuses[statusIndex] == 'completed'
                            ? AppThemeDark.greenColor
                            : AppThemeDark.focusAndButtonColor,
                        padding: EdgeInsets.symmetric(
                          vertical: context.paddingSmall,
                        ),
                      ),
                      onPressed: () {
                        _confirmUpdateStatus(
                          context,
                          order,
                          nextStatuses[statusIndex],
                        );
                      },
                      child: Text(
                        getStatusLabel(nextStatuses[statusIndex]),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: context.fontSmall,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(color: Colors.grey, fontSize: context.fontSmall),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: context.fontSmall,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _confirmUpdateStatus(
    BuildContext context,
    OrderEntity order,
    String newStatus,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppThemeDark.secondaryColor,
          title: Text(
            'Update Status',
            style: TextStyle(color: Colors.white, fontSize: context.fontMedium),
          ),
          content: Text(
            'Mark this order as "${getStatusLabel(newStatus)}"?',
            style: TextStyle(color: Colors.grey, fontSize: context.fontSmall),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: context.fontSmall,
                ),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: newStatus == 'completed'
                    ? AppThemeDark.greenColor
                    : AppThemeDark.focusAndButtonColor,
              ),
              onPressed: () {
                Navigator.pop(dialogContext);
                context.read<OrderCubit>().intend(
                  event: UpdateOrderIntend(),
                  orderId: order.id,
                  newStatus: newStatus,
                );
              },
              child: Text(
                'Confirm',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: context.fontSmall,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
