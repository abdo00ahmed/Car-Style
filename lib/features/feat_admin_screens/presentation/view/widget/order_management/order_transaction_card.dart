import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';

class OrderTransactionCard extends StatelessWidget {
  const OrderTransactionCard({
    required this.order,
    required this.onTap,
    required this.onAcceptRefund,
    required this.onDeclineRefund,
    required this.isRefundDecisionLoading,
    required this.areRefundDecisionsDisabled,
    required this.isDecliningRefund,
    required this.getStatusColor,
    required this.getPaymentStatusColor,
    super.key,
  });

  final OrderEntity order;
  final VoidCallback onTap;
  final VoidCallback onAcceptRefund;
  final VoidCallback onDeclineRefund;
  final bool isRefundDecisionLoading;
  final bool areRefundDecisionsDisabled;
  final bool isDecliningRefund;
  final Color Function(String) getStatusColor;
  final Color Function(String) getPaymentStatusColor;

  @override
  Widget build(BuildContext context) {
    final txnId = order.transactionId.isNotEmpty
        ? order.transactionId
        : 'TXN-${order.id.hashCode.abs().toString().padLeft(8, '0')}';

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppThemeDark.itemColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppThemeDark.textColor.withOpacity(0.06)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppThemeDark.focusAndButtonColor.withOpacity(
                            0.15,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.receipt,
                          color: AppThemeDark.focusAndButtonColor,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          txnId,
                          style: TextStyle(
                            color: AppThemeDark.textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: getPaymentStatusColor(
                      order.paymentStatus,
                    ).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: getPaymentStatusColor(order.paymentStatus),
                    ),
                  ),
                  child: Text(
                    order.paymentStatus.toUpperCase(),
                    style: TextStyle(
                      color: getPaymentStatusColor(order.paymentStatus),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            if (order.isRefundRequestPending) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFA500).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.currency_exchange,
                      color: Color(0xFFFFA500),
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      context.tr('refund_request_pending'),
                      style: const TextStyle(
                        color: Color(0xFFFFA500),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.type,
                        style: TextStyle(
                          color: AppThemeDark.textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${context.tr('customer')}: ${order.customer.isNotEmpty ? order.customer : "Valued Customer"}',
                        style: TextStyle(
                          color: AppThemeDark.textColor.withOpacity(0.6),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '\$${order.totalAmount.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppThemeDark.focusAndButtonColor,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(color: AppThemeDark.textColor.withOpacity(0.08)),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: getStatusColor(order.status).withOpacity(0.12),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    order.status.toLowerCase(),
                    style: TextStyle(
                      color: getStatusColor(order.status),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Row(
                  children: [
                    Icon(
                      order.paymentMethod.toLowerCase().contains('cash')
                          ? Icons.payments_outlined
                          : Icons.credit_card,
                      size: 14,
                      color: AppThemeDark.textColor.withOpacity(0.5),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      order.paymentMethod,
                      style: TextStyle(
                        color: AppThemeDark.textColor.withOpacity(0.6),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                Text(
                  order.mechanic == 'Not Assigned'
                      ? '⚠️ Unassigned'
                      : '👨‍🔧 ${order.mechanic.split('@').first}',
                  style: TextStyle(
                    color: order.mechanic == 'Not Assigned'
                        ? const Color(0xFFFFA500)
                        : AppThemeDark.textColor.withOpacity(0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            if (order.isRefundRequestPending) ...[
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: areRefundDecisionsDisabled
                          ? null
                          : onDeclineRefund,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppThemeDark.redColor,
                        side: BorderSide(
                          color: AppThemeDark.redColor.withValues(alpha: 0.7),
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: isRefundDecisionLoading && isDecliningRefund
                          ? SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppThemeDark.redColor,
                              ),
                            )
                          : const Icon(Icons.close, size: 17),
                      label: Text(
                        context.localizedText(
                          english: 'Decline',
                          arabic: 'رفض',
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: areRefundDecisionsDisabled
                          ? null
                          : onAcceptRefund,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppThemeDark.greenColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      icon: isRefundDecisionLoading && !isDecliningRefund
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check, size: 17),
                      label: Text(
                        context.localizedText(
                          english: 'Accept',
                          arabic: 'قبول',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
