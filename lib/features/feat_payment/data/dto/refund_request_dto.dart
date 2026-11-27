import 'package:motory_project/features/feat_payment/domain/entity/refund_request_entity.dart';

class RefundRequestDto {
  final String? orderId;
  final String? refundStatus;
  final String? refundRequestedAt;
  RefundRequestDto({this.orderId, this.refundStatus, this.refundRequestedAt});
  RefundRequestEntity toEntity() {
    return RefundRequestEntity(
      orderId: orderId ?? '',
      refundStatus: refundStatus ?? '',
      refundRequestedAt: refundRequestedAt ?? '',
    );
  }

  factory RefundRequestDto.fromJson(Map<String, dynamic> json) {
    return RefundRequestDto(
      orderId: json['orderId'] as String?,
      refundStatus: json['refundStatus'] as String?,
      refundRequestedAt: json['refundRequestedAt'] as String?,
    );
  }
}
