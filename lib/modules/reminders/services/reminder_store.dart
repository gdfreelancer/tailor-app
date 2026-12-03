import '../models/shop_reminder.dart';
class ReminderStore {
  ReminderStore._();
  static final ReminderStore instance = ReminderStore._();
  final List<ShopReminder> _items = [];
  List<ShopReminder> get items => List.unmodifiable(_items);
  ShopReminder add({required String title, required String note, required DateTime dueAt}) {
    final item = ShopReminder(id: DateTime.now().microsecondsSinceEpoch.toString(), title: title, note: note, dueAt: dueAt);
    _items.insert(0, item);
    return item;
  }
  void toggle(ShopReminder item) => item.isCompleted = !item.isCompleted;
  void delete(ShopReminder item) => _items.removeWhere((e) => e.id == item.id);
}
