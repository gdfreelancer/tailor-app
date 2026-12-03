import '../models/expense.dart';
class ExpenseStore {
  ExpenseStore._(); static final ExpenseStore instance=ExpenseStore._();
  final List<Expense> _items=[]; final List<String> _categories=['Rent','Electricity','Staff salary','Fabric','Thread','Buttons','Needles','Machine maintenance','Packaging','Other'];
  List<Expense> get expenses=>List.unmodifiable(_items); List<String> get categories=>List.unmodifiable(_categories);
  double get total=>_items.fold(0,(s,e)=>s+e.amount);
  String _id()=>'EXP-${DateTime.now().microsecondsSinceEpoch.toString().substring(8)}';
  Expense add({required String title,required double amount,required String category,required String method,required DateTime date,String notes=''}){final e=Expense(id:_id(),title:title,amount:amount,category:category,method:method,date:date,notes:notes);_items.insert(0,e);return e;}
  void update(Expense e,{required String title,required double amount,required String category,required String method,required DateTime date,required String notes}){e.title=title;e.amount=amount;e.category=category;e.method=method;e.date=date;e.notes=notes;}
  void delete(Expense e)=>_items.removeWhere((v)=>v.id==e.id);
  void addCategory(String value){final v=value.trim();if(v.isNotEmpty&&!_categories.contains(v))_categories.add(v);}
  void deleteCategory(String value){if(!_items.any((e)=>e.category==value))_categories.remove(value);}
}
