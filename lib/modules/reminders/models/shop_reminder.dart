class ShopReminder {
  ShopReminder({required this.id, required this.title, this.note = '', required this.dueAt, this.isCompleted = false});
  final String id;
  String title;
  String note;
  DateTime dueAt;
  bool isCompleted;
}
