import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../models/inventory_item.dart';
import '../services/inventory_store.dart';
import 'inventory_item_form_screen.dart';

class InventoryItemDetailsScreen extends StatefulWidget {
  const InventoryItemDetailsScreen({super.key, required this.item});
  final InventoryItem item;
  @override
  State<InventoryItemDetailsScreen> createState() => _InventoryItemDetailsScreenState();
}
class _InventoryItemDetailsScreenState extends State<InventoryItemDetailsScreen> {
  final _quantityController = TextEditingController();
  final _noteController = TextEditingController();
  String _reason = 'Purchase / restock';
  bool _stockIn = true;
  @override
  void dispose() { _quantityController.dispose(); _noteController.dispose(); super.dispose(); }

  Future<void> _deleteItem() async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context, backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(22))),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.all(22),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Delete stock item?', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          const Text('This removes this item and its movement history from this session.', textAlign: TextAlign.center),
          const SizedBox(height: 18),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(sheetContext, false), child: const Text('Cancel'))),
            const SizedBox(width: 10),
            Expanded(child: ElevatedButton(onPressed: () => Navigator.pop(sheetContext, true), child: const Text('Delete'))),
          ]),
        ]),
      ),
    );
    if (confirmed == true && mounted) { InventoryStore.instance.delete(widget.item); Navigator.pop(context); }
  }

  Future<void> _editItem() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => InventoryItemFormScreen(item: widget.item)));
    if (mounted) setState(() {});
  }

  void _updateStock() {
    final quantity = int.tryParse(_quantityController.text.trim()) ?? 0;
    if (quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a quantity greater than zero.')));
      return;
    }
    final success = InventoryStore.instance.adjust(
      widget.item, quantity: _stockIn ? quantity : -quantity,
      reason: _reason, note: _noteController.text.trim(),
    );
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Stock cannot become negative.')));
      return;
    }
    _quantityController.clear(); _noteController.clear(); setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      appBar: AppBar(title: const Text('Stock details'), actions: [
        IconButton(onPressed: _editItem, icon: const FaIcon(FontAwesomeIcons.penToSquare, size: 16)),
        IconButton(onPressed: _deleteItem, icon: const FaIcon(FontAwesomeIcons.trashCan, size: 15, color: AppColors.danger)),
      ]),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(item.category.toUpperCase(), style: const TextStyle(color: AppColors.muted, fontSize: 10)),
            Text(item.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text('${item.quantity} ${item.unit}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.brown)),
            Text(item.isLowStock ? 'Low stock • Reorder at ${item.reorderLevel}' : 'Stock level is healthy',
              style: TextStyle(color: item.isLowStock ? AppColors.danger : AppColors.success, fontSize: 11, fontWeight: FontWeight.w700)),
            const Divider(height: 22),
            _infoRow('Stock value', '₹${item.stockValue.toStringAsFixed(2)}'),
            _infoRow('Unit cost', '₹${item.unitCost.toStringAsFixed(2)}'),
            _infoRow('Supplier', item.supplier.isEmpty ? 'Not set' : item.supplier),
            _infoRow('Low stock alert', '${item.reorderLevel} ${item.unit}'),
          ]),
        ),
        const SizedBox(height: 18),
        const Text('Adjust stock', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
        const SizedBox(height: 10),
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: true, label: Text('Stock in'), icon: FaIcon(FontAwesomeIcons.arrowDown, size: 12)),
            ButtonSegment(value: false, label: Text('Stock out'), icon: FaIcon(FontAwesomeIcons.arrowUp, size: 12)),
          ],
          selected: {_stockIn}, onSelectionChanged: (values) => setState(() => _stockIn = values.first),
        ),
        const SizedBox(height: 10),
        TextField(controller: _quantityController, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Quantity (${item.unit})')),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: _reason, decoration: const InputDecoration(labelText: 'Reason'),
          items: (_stockIn
            ? ['Purchase / restock', 'Return from customer', 'Opening correction', 'Other']
            : ['Used in tailoring', 'Damaged / wastage', 'Returned to supplier', 'Stock correction', 'Other'])
            .map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
          onChanged: (value) => setState(() => _reason = value ?? 'Other'),
        ),
        const SizedBox(height: 10),
        TextField(controller: _noteController, decoration: const InputDecoration(labelText: 'Note (optional)')),
        const SizedBox(height: 12),
        SizedBox(height: 48, child: ElevatedButton(onPressed: _updateStock, child: const Text('Update stock'))),
        const SizedBox(height: 22),
        const Text('Stock movement history', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        if (item.movements.isEmpty) const Text('No stock movements recorded.', style: TextStyle(color: AppColors.muted)),
        ...item.movements.map((movement) => ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(backgroundColor: AppColors.background, child: FaIcon(
            movement.quantity > 0 ? FontAwesomeIcons.arrowDown : FontAwesomeIcons.arrowUp,
            size: 13, color: movement.quantity > 0 ? AppColors.success : AppColors.danger,
          )),
          title: Text(movement.reason, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          subtitle: Text('${movement.date.day}/${movement.date.month}/${movement.date.year} • ${movement.note}', style: const TextStyle(fontSize: 10)),
          trailing: Text('${movement.quantity > 0 ? '+' : ''}${movement.quantity}', style: const TextStyle(fontWeight: FontWeight.w900)),
        )),
      ]),
    );
  }

  Widget _infoRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(children: [
      Expanded(child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 11))),
      Text(value, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
    ]),
  );
}
