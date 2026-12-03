import '../../orders/models/tailor_order.dart';
import '../../orders/services/order_store.dart';
import '../models/payment_transaction.dart';
class PaymentStore {
  PaymentStore._(); static final PaymentStore instance = PaymentStore._();
  final List<PaymentTransaction> _transactions = [];
  void _syncAdvances() {
    for (final order in OrderStore.instance.orders) {
      final id = 'ADV-${order.id}';
      if (order.advance > 0 && !_transactions.any((t) => t.id == id)) {
        _transactions.add(PaymentTransaction(id: id, orderId: order.id, customerId: order.customerId, amount: order.advance, method: 'Advance', date: order.createdAt, type: PaymentType.collection, note: 'Advance recorded when the order was created'));
      }
    }
    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }
  List<PaymentTransaction> get transactions { _syncAdvances(); return List.unmodifiable(_transactions); }
  String _id() => 'PAY-${DateTime.now().microsecondsSinceEpoch.toString().substring(8)}';
  double collectedFor(String id) => OrderStore.instance.find(id)?.additionalPaid ?? 0;
  double refundedFor(String id) => OrderStore.instance.find(id)?.refunded ?? 0;
  double balanceFor(TailorOrder order) => order.balance;
  double get totalCollected => transactions.where((t)=>t.type==PaymentType.collection).fold(0,(s,t)=>s+t.amount);
  double get totalRefunded => transactions.where((t)=>t.type==PaymentType.refund).fold(0,(s,t)=>s+t.amount);
  double get outstanding => OrderStore.instance.orders.fold(0,(s,o)=>s+o.balance);
  List<PaymentTransaction> forOrder(String id) { _syncAdvances(); return _transactions.where((t)=>t.orderId==id).toList()..sort((a,b)=>b.date.compareTo(a.date)); }
  List<PaymentTransaction> forCustomer(String id) { _syncAdvances(); return _transactions.where((t)=>t.customerId==id).toList()..sort((a,b)=>b.date.compareTo(a.date)); }
  PaymentTransaction? add({required String orderId,required double amount,required String method,required DateTime date,PaymentType type=PaymentType.collection,String note=''}) {
    final order=OrderStore.instance.find(orderId); if(order==null||amount<=0)return null;
    if(type==PaymentType.collection&&amount>order.balance)return null;
    if(type==PaymentType.refund&&amount>(order.advance+order.additionalPaid-order.refunded))return null;
    if(type==PaymentType.collection){order.additionalPaid+=amount;}else{order.refunded+=amount;}
    final entry=PaymentTransaction(id:_id(),orderId:orderId,customerId:order.customerId,amount:amount,method:method,date:date,type:type,note:note);
    _transactions.insert(0,entry); return entry;
  }
}
