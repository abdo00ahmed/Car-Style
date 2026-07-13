class OrderEntity {
  final String id;
  final String customer;
  final String type;
  final double totalAmount;
  final String mechanic;
  final String status;
  final String email;
  OrderEntity({
    required this.id,
    required this.customer,
    required this.type,
    required this.totalAmount,
    required this.mechanic,
    required this.status,
    required this.email,
  });
}
