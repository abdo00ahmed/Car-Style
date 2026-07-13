import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit_states.dart';
import 'package:motory_project/features/register_feature/domain/Entity/register_user_entity.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit_states.dart';

class OrderManagementScreen extends StatefulWidget {
  const OrderManagementScreen({super.key});

  @override
  State<OrderManagementScreen> createState() => _OrderManagementScreenState();
}

class _OrderManagementScreenState extends State<OrderManagementScreen> {
  String selectedStatus = 'All';
  List<OrderEntity> allOrders = [];

  final List<String> statusFilter = [
    'All',
    'pending',
    'in_progress',
    'completed',
  ];

  List<RegisterUserEntity> technicians = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      context.read<OrderCubit>().intend(event: GetAllOrdersIntend());
    });
  }

  List<OrderEntity> getFilteredOrders() {
    if (selectedStatus == 'All') return allOrders;
    if (selectedStatus == 'pending') {
      return allOrders.where((o) => o.status == selectedStatus).toList();
    }
    if (selectedStatus == 'in_progress') {
      return allOrders.where((o) => o.status == selectedStatus).toList();
    }
    if (selectedStatus == 'completed') {
      return allOrders.where((o) => o.status == selectedStatus).toList();
    }
    return allOrders.where((o) => o.status == selectedStatus).toList();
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

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderCubit, OrderCubitStates>(
      listener: (context, state) {
        // لما يتعين Technician بنجاح، نرجع نجيب الـ orders تاني
        if (state is UpdateMechanicSuccessState) {
          context.read<OrderCubit>().intend(event: GetAllOrdersIntend());
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Technician assigned successfully'),
              backgroundColor: AppThemeDark.greenColor,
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
        if (state is GetAllOrdersSuccessState) {
          allOrders = state.orders;
        }

        return Scaffold(
          backgroundColor: AppThemeDark.primaryColor,
          appBar: AppBar(
            backgroundColor: AppThemeDark.primaryColor,
            elevation: 0,
            title: Text(
              'Order Management',
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: context.fontLarge,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: state is OrderLoadingState && allOrders.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.all(context.paddingMedium),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status Filter
                        SizedBox(
                          height: 50,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: statusFilter.length,
                            itemBuilder: (context, index) {
                              final status = statusFilter[index];
                              final isSelected = selectedStatus == status;
                              return Padding(
                                padding: EdgeInsets.only(
                                  right: context.paddingSmall,
                                ),
                                child: FilterChip(
                                  label: Text(
                                    status == 'All'
                                        ? 'All'
                                        : getStatusLabel(status),
                                    style: TextStyle(
                                      color: isSelected
                                          ? Colors.white
                                          : AppThemeDark.textColor,
                                      fontSize: context.fontSmall,
                                    ),
                                  ),
                                  backgroundColor: isSelected
                                      ? AppThemeDark.pink
                                      : AppThemeDark.itemColor,
                                  onSelected: (_) {
                                    setState(() {
                                      selectedStatus = status;
                                    });
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                        SizedBox(height: context.paddingMedium),
                        // Orders List
                        getFilteredOrders().isEmpty
                            ? Center(
                                child: Padding(
                                  padding: EdgeInsets.only(
                                    top: context.paddingMedium * 4,
                                  ),
                                  child: Text(
                                    'No orders found',
                                    style: TextStyle(
                                      color: AppThemeDark.textColor,
                                      fontSize: context.fontMedium,
                                    ),
                                  ),
                                ),
                              )
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: getFilteredOrders().length,
                                itemBuilder: (context, index) {
                                  return _buildOrderCard(
                                    context,
                                    getFilteredOrders()[index],
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildOrderCard(BuildContext context, OrderEntity order) {
    return GestureDetector(
      onTap: () => _showOrderDetailsSheet(context, order),
      child: Container(
        margin: EdgeInsets.only(bottom: context.paddingMedium),
        padding: EdgeInsets.all(context.paddingMedium),
        decoration: BoxDecoration(
          color: AppThemeDark.itemColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppThemeDark.pink.withOpacity(0.18),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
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
                    'Order #${shortId(order.id)}...',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppThemeDark.textColor,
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
            SizedBox(height: context.paddingSmall),
            _buildInfoRow(context, 'Customer:', order.customer),
            SizedBox(height: context.paddingSmall / 2),
            _buildInfoRow(context, 'Technician:', order.mechanic),
            SizedBox(height: context.paddingSmall / 2),
            _buildInfoRow(context, 'Service:', order.type),
            SizedBox(height: context.paddingMedium),
            // Assign Technician Button
            if (order.mechanic == 'Not Assigned')
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppThemeDark.pink,
                    padding: EdgeInsets.symmetric(
                      vertical: context.paddingSmall,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    _showAssignTechnicianDialog(context, order);
                    await context.read<RegisterCubit>().intend(
                      GetUserByRoleIntend(),
                      role: 'mechanic',
                    );
                  },

                  child: Text(
                    'Assign Technician',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: context.fontSmall,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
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
            color: AppThemeDark.textColor,
            fontSize: context.fontSmall,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  void _showOrderDetailsSheet(BuildContext context, OrderEntity order) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppThemeDark.primaryColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.all(context.paddingMedium),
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
                  color: AppThemeDark.textColor,
                  fontSize: context.fontMedium,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: context.paddingMedium),
              _buildDetailRow(context, 'Order ID', '${shortId(order.id)}...'),
              _buildDetailRow(context, 'Customer', order.customer),
              _buildDetailRow(context, 'Technician', order.mechanic),
              _buildDetailRow(context, 'Service', order.type),
              _buildDetailRow(context, 'Status', getStatusLabel(order.status)),
              _buildDetailRow(
                context,
                'Amount',
                '\$${order.totalAmount.toStringAsFixed(2)}',
              ),
            ],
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
              color: AppThemeDark.textColor,
              fontSize: context.fontSmall,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showAssignTechnicianDialog(BuildContext context, OrderEntity order) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppThemeDark.primaryColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: AppThemeDark.pink.withOpacity(0.18),
              width: 1,
            ),
          ),
          title: Text(
            'Assign Technician',
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: context.fontMedium,
            ),
          ),
          content: BlocConsumer<RegisterCubit, RegisterCubitStates>(
            listener: (BuildContext context, RegisterCubitStates state) {
              if (state is GetUsersByRoleSuccess) {
                technicians = state.data ?? [];
              }
            },
            builder: (BuildContext context, RegisterCubitStates state) {
              if (state is RegisterCubitLoading) {
                return Center(child: const CircularProgressIndicator());
              } else if (state is RegisterCubitError) {
                return Center(child: Text('Error Fetching Technicians'));
              } else {
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  children: technicians.map((tech) {
                    return Padding(
                      padding: EdgeInsets.symmetric(
                        vertical: context.paddingSmall / 2,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppThemeDark.pink,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            // بيبعت الـ order.id والـ tech name للـ Cubit
                            context.read<OrderCubit>().intend(
                              event: UpdateMechanicIntend(),
                              orderId: order.id,
                              mechanicEmail: tech.email,
                            );
                          },
                          child: Text(
                            tech.userName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: context.fontSmall,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                );
              }
            },
          ),
        );
      },
    );
  }

  String shortId(String id) {
    if (id.length <= 8) return id;
    return '${id.substring(0, 8)}...';
  }
}
