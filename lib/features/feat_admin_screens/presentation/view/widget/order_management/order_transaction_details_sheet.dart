import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit.dart';
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit_states.dart';

Future<void> showOrderTransactionDetailsSheet(
  BuildContext context, {
  required OrderEntity order,
  required Color Function(String) getStatusColor,
  required Color Function(String) getPaymentStatusColor,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppThemeDark.primaryColor,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => OrderTransactionDetailsSheet(
      pageContext: context,
      order: order,
      getStatusColor: getStatusColor,
      getPaymentStatusColor: getPaymentStatusColor,
    ),
  );
}

class OrderTransactionDetailsSheet extends StatelessWidget {
  const OrderTransactionDetailsSheet({
    required this.pageContext,
    required this.order,
    required this.getStatusColor,
    required this.getPaymentStatusColor,
    super.key,
  });

  final BuildContext pageContext;
  final OrderEntity order;
  final Color Function(String) getStatusColor;
  final Color Function(String) getPaymentStatusColor;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.85,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, scrollController) => SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SheetHandle(),
            const SizedBox(height: 18),
            _buildHeader(context),
            const SizedBox(height: 18),
            _buildPaymentDetails(context),
            const SizedBox(height: 14),
            _buildCustomerDetails(context),
            const SizedBox(height: 14),
            _buildOrderBreakdown(context),
            const SizedBox(height: 18),
            _buildTechnicianAssignment(context),
            const SizedBox(height: 14),
            _buildOrderStatusOptions(context),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final paymentColor = getPaymentStatusColor(order.paymentStatus);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          context.tr('transaction_details'),
          style: TextStyle(
            color: AppThemeDark.textColor,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: paymentColor.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            order.paymentStatus.toUpperCase(),
            style: TextStyle(
              color: paymentColor,
              fontWeight: FontWeight.bold,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentDetails(BuildContext context) {
    return _DetailsSection(
      title: 'Payment & Identifier',
      children: [
        _DetailRow(
          label: 'Transaction ID',
          value: order.transactionId.isNotEmpty
              ? order.transactionId
              : 'TXN-${order.id.hashCode.abs()}',
        ),
        _DetailRow(label: 'Order ID', value: order.id),
        _DetailRow(label: 'Payment Method', value: order.paymentMethod),
        _DetailRow(label: 'Payment Status', value: order.paymentStatus),
        _DetailRow(label: 'Order Status', value: order.status),
        if (order.refundStatus != null &&
            order.refundStatus!.trim().isNotEmpty &&
            order.refundStatus!.toLowerCase() != 'none')
          _DetailRow(
            label: context.tr('refund_status'),
            value: order.refundStatus!,
          ),
        if (order.createdAt.isNotEmpty)
          _DetailRow(label: 'Created At', value: order.createdAt),
      ],
    );
  }

  Widget _buildCustomerDetails(BuildContext context) {
    return _DetailsSection(
      title: context.tr('customer_info'),
      children: [
        _DetailRow(label: context.tr('customer'), value: order.customer),
        _DetailRow(label: context.tr('email_address'), value: order.email),
        _DetailRow(
          label: context.tr('customer_phone'),
          value: order.phone.isNotEmpty ? order.phone : 'Not provided',
        ),
        _DetailRow(
          label: context.tr('vehicle_details'),
          value: order.vehicle.isNotEmpty ? order.vehicle : 'Unspecified',
        ),
        _DetailRow(
          label: context.tr('service_location'),
          value: order.address.isNotEmpty ? order.address : 'Downtown Hub',
        ),
        if (order.notes.isNotEmpty)
          _DetailRow(label: 'Customer Notes', value: order.notes),
      ],
    );
  }

  Widget _buildOrderBreakdown(BuildContext context) {
    final itemRows = order.items.isNotEmpty
        ? order.items
              .map(
                (item) => _AmountRow(
                  label: '${item.name} (x${item.quantity})',
                  amount: item.totalPrice,
                ),
              )
              .toList()
        : [_AmountRow(label: order.type, amount: order.totalAmount)];

    return _DetailsSection(
      title: context.tr('order_breakdown'),
      children: [
        ...itemRows,
        const Divider(height: 16),
        _AmountRow(
          label: context.tr('total'),
          amount: order.totalAmount,
          emphasize: true,
        ),
      ],
    );
  }

  Widget _buildTechnicianAssignment(BuildContext context) {
    return _DetailsSection(
      title: 'Technician Assignment',
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Assigned:',
              style: TextStyle(
                color: AppThemeDark.textColor.withValues(alpha: 0.7),
                fontSize: 13,
              ),
            ),
            Text(
              order.mechanic,
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: 13,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppThemeDark.focusAndButtonColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () {
              Navigator.pop(context);
              showDialog<void>(
                context: pageContext,
                builder: (_) => _TechnicianAssignmentDialog(
                  order: order,
                  pageContext: pageContext,
                ),
              );
              pageContext.read<RegisterCubit>().intend(
                GetUserByRoleIntend(),
                role: 'mechanic',
              );
            },
            icon: const Icon(Icons.person_add, color: Colors.white, size: 18),
            label: Text(
              context.tr('assign_technician'),
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOrderStatusOptions(BuildContext context) {
    const statuses = ['pending', 'in_progress', 'completed'];
    return _DetailsSection(
      title: context.tr('update_order_status'),
      children: [
        Wrap(
          spacing: 8,
          children: statuses.map((status) {
            final isCurrent = order.status == status;
            return ChoiceChip(
              label: Text(status),
              selected: isCurrent,
              selectedColor: getStatusColor(status),
              backgroundColor: AppThemeDark.primaryColor,
              labelStyle: TextStyle(
                color: isCurrent ? Colors.white : AppThemeDark.textColor,
                fontSize: 12,
              ),
              onSelected: (selected) {
                if (!selected || isCurrent) return;
                Navigator.pop(context);
                pageContext.read<OrderCubit>().intend(
                  event: UpdateOrderIntend(),
                  orderId: order.id,
                  newStatus: status,
                );
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 44,
        height: 4,
        decoration: BoxDecoration(
          color: AppThemeDark.textColor.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

class _DetailsSection extends StatelessWidget {
  const _DetailsSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppThemeDark.textColor.withValues(alpha: 0.06),
        ),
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
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppThemeDark.textColor.withValues(alpha: 0.6),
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

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.amount,
    this.emphasize = false,
  });

  final String label;
  final double amount;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final color = emphasize
        ? AppThemeDark.focusAndButtonColor
        : AppThemeDark.textColor;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppThemeDark.textColor,
              fontSize: emphasize ? 15 : 13,
              fontWeight: emphasize ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              color: color,
              fontSize: emphasize ? 18 : 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _TechnicianAssignmentDialog extends StatelessWidget {
  const _TechnicianAssignmentDialog({
    required this.order,
    required this.pageContext,
  });

  final OrderEntity order;
  final BuildContext pageContext;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppThemeDark.primaryColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        context.tr('assign_technician'),
        style: TextStyle(
          color: AppThemeDark.textColor,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      content: BlocBuilder<RegisterCubit, RegisterCubitStates>(
        builder: (context, state) {
          if (state is RegisterCubitLoading) {
            return const SizedBox(
              height: 100,
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is RegisterCubitError) {
            return Text(
              state.message,
              style: TextStyle(color: AppThemeDark.redColor),
            );
          }

          final technicians = state is GetUsersByRoleSuccess
              ? state.data ?? const []
              : const [];
          if (technicians.isEmpty) {
            return Text(
              'No mechanics found in the system.',
              style: TextStyle(color: AppThemeDark.textColor),
            );
          }

          return SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: technicians.map((technician) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppThemeDark.itemColor,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(
                            color: AppThemeDark.focusAndButtonColor.withValues(
                              alpha: 0.3,
                            ),
                          ),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        pageContext.read<OrderCubit>().intend(
                          event: UpdateMechanicIntend(),
                          orderId: order.id,
                          mechanicEmail: technician.email,
                        );
                      },
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: AppThemeDark.focusAndButtonColor,
                            child: Text(
                              technician.userName.isNotEmpty
                                  ? technician.userName[0].toUpperCase()
                                  : 'M',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              technician.userName,
                              style: TextStyle(
                                color: AppThemeDark.textColor,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }
}
