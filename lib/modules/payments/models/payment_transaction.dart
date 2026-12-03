enum PaymentType { collection, refund }

class PaymentTransaction {
  PaymentTransaction({required this.id, required this.orderId, required this.customerId, required this.amount, required this.method, required this.date, required this.type, this.note = ''});
  final String id;
  final String orderId;
  final String customerId;
  final double amount;
  final String method;
  final DateTime date;
  final PaymentType type;
  final String note;
}
