class OrderGarmentItem {
  OrderGarmentItem({
    required this.id,
    required this.garment,
    this.quantity = 1,
    this.unitPrice = 0,
    this.measurementProfileId,
    this.designDetails = '',
  });

  final String id;
  String garment;
  int quantity;
  double unitPrice;
  String? measurementProfileId;
  String designDetails;

  double get total => quantity * unitPrice;
}

class OrderStatusEntry {
  OrderStatusEntry({required this.status, required this.at, this.note = ''});
  final String status;
  final DateTime at;
  final String note;
}

class DeliveryDateEntry {
  DeliveryDateEntry({required this.previousDate, required this.newDate, DateTime? changedAt}) : changedAt = changedAt ?? DateTime.now();
  final DateTime previousDate;
  final DateTime newDate;
  final DateTime changedAt;
}

class TailorOrder {
  TailorOrder({
    required this.id,
    required this.customerId,
    required this.items,
    required this.deliveryDate,
    this.status = 'New Order',
    this.discount = 0,
    this.advance = 0,
    this.notes = '',
    this.referencePhoto = '',
    DateTime? createdAt,
    List<OrderStatusEntry>? timeline,
    List<DeliveryDateEntry>? deliveryHistory,
  })  : createdAt = createdAt ?? DateTime.now(),
        timeline = timeline ?? [OrderStatusEntry(status: status, at: DateTime.now())],
        deliveryHistory = deliveryHistory ?? [];

  final String id;
  final String customerId;
  final DateTime createdAt;
  DateTime deliveryDate;
  String status;
  double discount;
  double advance;
  String notes;
  String referencePhoto;
  final List<OrderGarmentItem> items;
  final List<OrderStatusEntry> timeline;
  final List<DeliveryDateEntry> deliveryHistory;

  double get subtotal => items.fold(0, (sum, item) => sum + item.total);
  double get total => (subtotal - discount).clamp(0, double.infinity).toDouble();
  double get balance => (total - advance).clamp(0, double.infinity).toDouble();
}

const orderStatuses = [
  'New Order',
  'Measurement Pending',
  'Measurement Completed',
  'Cutting',
  'Stitching',
  'Trial/Fitting',
  'Alteration',
  'Ready for Delivery',
  'Delivered',
  'Cancelled',
];
