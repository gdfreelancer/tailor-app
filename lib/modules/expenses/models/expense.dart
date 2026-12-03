class Expense {
  Expense({required this.id, required this.title, required this.amount, required this.category, required this.method, required this.date, this.notes = ''});
  final String id;
  String title;
  double amount;
  String category;
  String method;
  DateTime date;
  String notes;
}
