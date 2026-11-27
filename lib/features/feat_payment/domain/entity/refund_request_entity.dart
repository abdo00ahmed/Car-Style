class RefundRequestEntity {
  final String orderId;
  final String refundStatus;
  final String refundRequestedAt;
  RefundRequestEntity({
    required this.orderId,
    required this.refundStatus,
    required this.refundRequestedAt,
  });
}
