import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:motory_project/core/localization/app_localizations.dart';
import 'package:motory_project/core/widgets/premium_confirmation_dialog.dart';
import 'package:motory_project/features/feat_customer_screens/domain/Entity/order_entity.dart';

enum RefundRequestStatus { none, processing, approved, rejected }

class CustomerOrderCard extends StatelessWidget {
  const CustomerOrderCard({
    super.key,
    required this.order,
    required this.statusColor,
    required this.statusLabel,
    required this.refundStatus,
    required this.onTap,
    required this.onRefundRequest,
    this.isRefundRequestLoading = false,
  });

  final OrderEntity order;
  final Color statusColor;
  final String statusLabel;
  final RefundRequestStatus refundStatus;
  final VoidCallback onTap;
  final VoidCallback onRefundRequest;
  final bool isRefundRequestLoading;

  bool get _isPaid =>
      _isPaidStatus(order.paymentStatus) || _isPaidStatus(order.status);

  bool _isPaidStatus(String value) {
    final normalizedStatus = value.trim().toLowerCase();
    return normalizedStatus.contains('paid') &&
        !normalizedStatus.contains('pending') &&
        !normalizedStatus.contains('unpaid') &&
        !normalizedStatus.contains('refunded');
  }

  @override
  Widget build(BuildContext context) {
    final shortId = order.id.length > 8 ? order.id.substring(0, 8) : order.id;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppThemeDark.itemColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: AppThemeDark.textColor.withValues(alpha: 0.06),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _OrderCardHeader(
              orderId: shortId,
              statusColor: statusColor,
              statusLabel: statusLabel,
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
            if (order.vehicle.isNotEmpty) ...[
              const SizedBox(height: 12),
              _OrderVehicleLabel(vehicle: order.vehicle),
            ],
            Divider(
              height: 20,
              color: AppThemeDark.textColor.withValues(alpha: 0.08),
            ),
            _OrderCardSummary(order: order),
            if (refundStatus != RefundRequestStatus.none) ...[
              const SizedBox(height: 14),
              _RefundStatusBanner(status: refundStatus),
            ] else if (_isPaid) ...[
              const SizedBox(height: 14),
              _RefundRequestButton(
                isLoading: isRefundRequestLoading,
                onPressed: _showRefundRequestDialog,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _showRefundRequestDialog(BuildContext context) async {
    final isArabic = context.isArabic;
    final confirmed = await showPremiumConfirmationDialog(
      context: context,
      title: isArabic ? 'تأكيد طلب استرداد المبلغ' : 'Confirm refund request',
      message: isArabic
          ? 'هل ترغب في تقديم طلب استرداد لهذا الطلب؟ ستتم مراجعة الطلب من قِبل الإدارة، ويمكنك إلغاء هذا الإجراء الآن.'
          : 'Would you like to submit a refund request for this order? Our administration will review your request. You may cancel this action.',
      confirmLabel: isArabic ? 'إرسال الطلب' : 'Submit request',
      cancelLabel: isArabic ? 'إلغاء' : 'Cancel',
      icon: Icons.currency_exchange,
    );
    if (!confirmed || !context.mounted) return;

    onRefundRequest();
  }
}

Future<void> showRefundRequestSubmittedDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) =>
        _RefundRequestDialog(onClose: () => Navigator.of(dialogContext).pop()),
  );
}

class _OrderCardHeader extends StatelessWidget {
  const _OrderCardHeader({
    required this.orderId,
    required this.statusColor,
    required this.statusLabel,
  });

  final String orderId;
  final Color statusColor;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '#${orderId.toUpperCase()}',
          style: TextStyle(
            color: AppThemeDark.textColor.withValues(alpha: 0.5),
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: statusColor),
          ),
          child: Text(
            statusLabel,
            style: TextStyle(
              color: statusColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}

class _OrderVehicleLabel extends StatelessWidget {
  const _OrderVehicleLabel({required this.vehicle});

  final String vehicle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          Icons.directions_car,
          size: 15,
          color: AppThemeDark.focusAndButtonColor,
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            vehicle,
            style: TextStyle(
              color: AppThemeDark.textColor.withValues(alpha: 0.8),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _OrderCardSummary extends StatelessWidget {
  const _OrderCardSummary({required this.order});

  final OrderEntity order;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            order.mechanic == 'Not Assigned'
                ? context.tr('awaiting_assignment')
                : '👨‍🔧 ${order.mechanic}',
            style: TextStyle(
              color: AppThemeDark.textColor.withValues(alpha: 0.6),
              fontSize: 12,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '\$${order.totalAmount.toStringAsFixed(2)}',
          style: TextStyle(
            color: AppThemeDark.focusAndButtonColor,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _RefundRequestButton extends StatelessWidget {
  const _RefundRequestButton({
    required this.onPressed,
    required this.isLoading,
  });

  final Future<void> Function(BuildContext) onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : () => onPressed(context),
        icon: isLoading
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.currency_exchange),
        label: Text(context.tr('refund_request_button')),
        style: OutlinedButton.styleFrom(
          foregroundColor: AppThemeDark.focusAndButtonColor,
          side: BorderSide(
            color: AppThemeDark.focusAndButtonColor.withValues(alpha: 0.7),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}

class _RefundStatusBanner extends StatelessWidget {
  const _RefundStatusBanner({required this.status});

  final RefundRequestStatus status;

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon, String labelKey) = switch (status) {
      RefundRequestStatus.processing => (
        AppThemeDark.focusAndButtonColor,
        Icons.hourglass_top_rounded,
        'refund_processing_card',
      ),
      RefundRequestStatus.approved => (
        AppThemeDark.greenColor,
        Icons.check_circle_outline,
        'refund_approved_card',
      ),
      RefundRequestStatus.rejected => (
        Colors.redAccent,
        Icons.info_outline,
        'refund_rejected_card',
      ),
      RefundRequestStatus.none => (
        AppThemeDark.textColor,
        Icons.info_outline,
        '',
      ),
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              context.tr(labelKey),
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RefundRequestDialog extends StatelessWidget {
  const _RefundRequestDialog({required this.onClose});

  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final accentColor = AppThemeDark.focusAndButtonColor;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
        decoration: BoxDecoration(
          color: AppThemeDark.itemColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: accentColor.withValues(alpha: 0.35)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.hourglass_top_rounded,
                color: accentColor,
                size: 30,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              context.tr('refund_processing_title'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              context.tr('refund_processing_message'),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppThemeDark.textColor.withValues(alpha: 0.72),
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onClose,
                style: ElevatedButton.styleFrom(
                  backgroundColor: accentColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(context.tr('refund_dialog_close')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
