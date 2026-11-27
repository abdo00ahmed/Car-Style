import 'package:motory_project/features/feat_payment/domain/entity/payment_entity.dart';

class PaymentDto {
  String? clientSecret;
  String? checkoutUrl;
  String? publicKey;
  bool? reused;
  PaymentDto({
    this.clientSecret,
    this.checkoutUrl,
    this.publicKey,
    this.reused,
  });
  PaymentDto.fromJson(Map<String, dynamic> json) {
    clientSecret = json['clientSecret'];
    checkoutUrl = json['checkoutUrl'];
    publicKey = json['publicKey'];
    reused = json['reused'];
  }
  PaymentEntity toEntity() {
    return PaymentEntity(
      clientSecret: clientSecret ?? '',
      checkoutUrl: checkoutUrl ?? '',
      publicKey: publicKey ?? '',
      reused: reused ?? false,
    );
  }
}
