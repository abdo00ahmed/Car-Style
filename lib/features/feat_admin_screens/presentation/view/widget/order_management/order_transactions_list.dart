import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/features/feat_admin_screens/presentation/view/widget/order_management/order_transaction_card.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';

class OrderTransactionsList extends StatelessWidget {
  const OrderTransactionsList({
    required this.orders,
    required this.onOrderTap,
    required this.onAcceptRefund,
    required this.onDeclineRefund,
    required this.processingRefundOrderId,
    required this.processingRefundAction,
    required this.getStatusColor,
    required this.getPaymentStatusColor,
    super.key,
  });

  final List<OrderEntity> orders;
  final ValueChanged<OrderEntity> onOrderTap;
  final ValueChanged<OrderEntity> onAcceptRefund;
  final ValueChanged<OrderEntity> onDeclineRefund;
  final String? processingRefundOrderId;
  final String? processingRefundAction;
  final Color Function(String) getStatusColor;
  final Color Function(String) getPaymentStatusColor;

  @override
  Widget build(BuildContext context) {
    if (orders.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 60,
                color: AppThemeDark.textColor.withOpacity(0.3),
              ),
              const SizedBox(height: 12),
              Text(
                'No transactions match the selected filters.',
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

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: orders.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final order = orders[index];
        return OrderTransactionCard(
          order: order,
          onTap: () => onOrderTap(order),
          onAcceptRefund: () => onAcceptRefund(order),
          onDeclineRefund: () => onDeclineRefund(order),
          isRefundDecisionLoading: processingRefundOrderId == order.id,
          areRefundDecisionsDisabled: processingRefundOrderId != null,
          isDecliningRefund: processingRefundAction == 'decline',
          getStatusColor: getStatusColor,
          getPaymentStatusColor: getPaymentStatusColor,
        );
      },
    );
  }
}
