import '../../customers/services/customer_store.dart';
import '../models/tailor_order.dart';

class OrderStore {
  OrderStore._();
  static final OrderStore instance = OrderStore._();

  final List<TailorOrder> _orders = [];
  List<TailorOrder> get orders => List.unmodifiable(_orders);

  String _newId() => 'ORD-${DateTime.now().microsecondsSinceEpoch.toString().substring(7)}';

  TailorOrder create({
    required String customerId,
    required List<OrderGarmentItem> items,
    required DateTime deliveryDate,
    required double discount,
    required double advance,
    required String notes,
    required String referencePhoto,
  }) {
    final order = TailorOrder(
      id: _newId(),
      customerId: customerId,
      items: items,
      deliveryDate: deliveryDate,
      discount: discount,
      advance: advance,
      notes: notes,
      referencePhoto: referencePhoto,
    );
    _orders.insert(0, order);
    return order;
  }

  void update(
    TailorOrder order, {
    required List<OrderGarmentItem> items,
    required DateTime deliveryDate,
    required double discount,
    required double advance,
    required String notes,
    required String referencePhoto,
  }) {
    order.items
      ..clear()
      ..addAll(items);
    order
      ..deliveryDate = deliveryDate
      ..discount = discount
      ..advance = advance
      ..notes = notes
      ..referencePhoto = referencePhoto;
  }

  void updateStatus(TailorOrder order, String status, {String note = ''}) {
    if (order.status == status) return;
    order.status = status;
    order.timeline.insert(0, OrderStatusEntry(status: status, at: DateTime.now(), note: note));
  }

  void delete(TailorOrder order) => _orders.removeWhere((item) => item.id == order.id);

  TailorOrder? find(String id) {
    for (final order in _orders) {
      if (order.id == id) return order;
    }
    return null;
  }

  List<TailorOrder> forCustomer(String customerId) =>
      _orders.where((order) => order.customerId == customerId).toList();

  String customerName(String customerId) =>
      CustomerStore.instance.find(customerId)?.name ?? 'Unknown customer';
}
