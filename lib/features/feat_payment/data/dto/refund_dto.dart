import 'package:motory_project/features/feat_payment/domain/entity/refund_entity.dart';

class RefundDto {
  String? orderId;
  String? status;
  RefundDto({this.orderId, this.status});
  RefundDto.fromJson(Map<String, dynamic> json) {
    orderId = json['order_id'];
    status = json['status'];
  }
  RefundEntity toEntity() {
    return RefundEntity(orderId: orderId ?? '', status: status ?? '');
  }
}
