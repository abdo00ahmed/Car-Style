class PaymentEntity {
  String clientSecret;
  String checkoutUrl;
  String publicKey;
  bool reused;
  PaymentEntity({
    required this.clientSecret,
    required this.checkoutUrl,
    required this.publicKey,
    required this.reused,
  });
}
