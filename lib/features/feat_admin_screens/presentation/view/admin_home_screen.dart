import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/extension/responsive_extension.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/order_management_screen.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/admin_home/admin_analytics_section.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/admin_home/admin_metric_tile.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/admin_home/admin_summary_card.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit_states.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  List<OrderEntity> _orders = [];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      if (!mounted) return;
      context.read<OrderCubit>().intend(event: GetAllOrdersIntend());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderCubit, OrderCubitStates>(
      listener: (context, state) {
        if (state is OrderErrorState) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message), backgroundColor: Colors.red),
          );
        }
      },
      builder: (context, state) {
        if (state is GetAllOrdersSuccessState) {
          _orders = state.orders;
        }

        final totalRevenue = _orders.fold<double>(
          0,
          (sum, order) => sum + order.totalAmount,
        );
        final completed = _orders
            .where((order) => order.status == 'completed')
            .length;
        final pending = _orders
            .where((order) => order.status == 'pending')
            .length;
        final inProgress = _orders
            .where((order) => order.status == 'in_progress')
            .length;
        final averageTicket = _orders.isEmpty
            ? 0.0
            : totalRevenue / _orders.length;

        final monthlyRevenue = [82, 96, 76, 110, 130, 118, 146];

        return Scaffold(
          backgroundColor: AppThemeDark.primaryColor,
          appBar: AppBar(
            backgroundColor: AppThemeDark.primaryColor,
            title: Text(context.tr('admin_dashboard')),
            automaticallyImplyLeading: false,
            actions: [
              IconButton(
                tooltip: 'Roadside assistance dispatch',
                onPressed: () =>
                    Navigator.of(context).pushNamed('/roadside-admin'),
                icon: const Icon(Icons.support_agent_rounded),
              ),
            ],
          ),
          body: state is OrderLoadingState && _orders.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: EdgeInsets.all(context.paddingMedium),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('financial_summary'),
                        style: TextStyle(
                          color: AppThemeDark.textColor,
                          fontSize: context.fontLarge,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: context.paddingSmall),
                      AdminSummaryCard(
                        title: context.tr('total_revenue'),
                        value: '\$${totalRevenue.toStringAsFixed(0)}',
                        icon: Icons.attach_money,
                        accent: AppThemeDark.greenColor,
                      ),
                      SizedBox(height: context.paddingMedium),
                      GridView.count(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        crossAxisCount: 2,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.55,
                        children: [
                          AdminMetricTile(
                            label: context.tr('completed_orders'),
                            value: '$completed',
                            accent: AppThemeDark.greenColor,
                          ),
                          AdminMetricTile(
                            label: context.tr('pending_orders'),
                            value: '$pending',
                            accent: AppThemeDark.focusAndButtonColor,
                          ),
                          AdminMetricTile(
                            label: context.tr('in_progress_orders'),
                            value: '$inProgress',
                            accent: AppThemeDark.pink,
                          ),
                          AdminMetricTile(
                            label: context.tr('average_order'),
                            value: '\$${averageTicket.toStringAsFixed(0)}',
                            accent: AppThemeDark.redColor,
                          ),
                        ],
                      ),
                      SizedBox(height: context.paddingMedium),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppThemeDark.pink,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const OrderManagementScreen(),
                              ),
                            );
                          },
                          icon: const Icon(
                            Icons.receipt_long,
                            color: Colors.white,
                          ),
                          label: Text(
                            context.tr('transactions_management'),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                      SizedBox(height: context.paddingLarge),
                      AdminAnalyticsSection(monthlyRevenue: monthlyRevenue),
                    ],
                  ),
                ),
        );
      },
    );
  }
}
