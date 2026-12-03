import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../services/expense_store.dart';

class ExpenseCategoriesScreen extends StatefulWidget {
  const ExpenseCategoriesScreen({super.key});
  @override
  State<ExpenseCategoriesScreen> createState() => _ExpenseCategoriesScreenState();
}
class _ExpenseCategoriesScreenState extends State<ExpenseCategoriesScreen> {
  final _text = TextEditingController();
  @override
  void dispose() { _text.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Expense categories')),
    floatingActionButton: FloatingActionButton(
      onPressed: _add, backgroundColor: AppColors.brown,
      child: const FaIcon(FontAwesomeIcons.plus, color: Colors.white, size: 16),
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: ExpenseStore.instance.categories.map((category) => ListTile(
        title: Text(category, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
        trailing: IconButton(
          icon: const FaIcon(FontAwesomeIcons.trashCan, size: 14, color: AppColors.danger),
          onPressed: () {
            final inUse = ExpenseStore.instance.expenses.any((expense) => expense.category == category);
            if (inUse) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This category is used by expenses.')));
            } else {
              setState(() => ExpenseStore.instance.deleteCategory(category));
            }
          },
        ),
      )).toList(),
    ),
  );
  Future<void> _add() async {
    _text.clear();
    final added = await showModalBottomSheet<bool>(
      context: context, isScrollControlled: true, backgroundColor: AppColors.surface,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(sheetContext).viewInsets.bottom + 20),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: _text, decoration: const InputDecoration(labelText: 'Category name')),
          const SizedBox(height: 14),
          ElevatedButton(onPressed: () => Navigator.pop(sheetContext, true), child: const Text('Add category')),
        ]),
      ),
    );
    if (added == true && _text.text.trim().isNotEmpty) {
      setState(() => ExpenseStore.instance.addCategory(_text.text.trim()));
    }
  }
}
