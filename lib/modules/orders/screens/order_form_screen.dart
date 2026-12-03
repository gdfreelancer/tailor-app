import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../customers/models/customer.dart';
import '../../customers/services/customer_store.dart';
import '../../measurements/models/measurement_profile.dart';
import '../models/tailor_order.dart';
import '../services/order_store.dart';

class OrderFormScreen extends StatefulWidget {
  const OrderFormScreen({super.key, this.order});
  final TailorOrder? order;
  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _discount = TextEditingController();
  final _advance = TextEditingController();
  final _notes = TextEditingController();
  final _photo = TextEditingController();
  final List<OrderGarmentItem> _items = [];
  String? _customerId;
  DateTime _deliveryDate = DateTime.now().add(const Duration(days: 7));
  bool get _editing => widget.order != null;

  @override
  void initState() {
    super.initState();
    final order = widget.order;
    if (order != null) {
      _customerId = order.customerId;
      _items.addAll(order.items.map((item) => OrderGarmentItem(
        id: item.id, garment: item.garment, quantity: item.quantity,
        unitPrice: item.unitPrice, measurementProfileId: item.measurementProfileId,
        designDetails: item.designDetails,
      )));
      _deliveryDate = order.deliveryDate;
      _discount.text = order.discount.toStringAsFixed(0);
      _advance.text = order.advance.toStringAsFixed(0);
      _notes.text = order.notes;
      _photo.text = order.referencePhoto;
    }
  }

  @override
  void dispose() {
    _discount.dispose(); _advance.dispose(); _notes.dispose(); _photo.dispose();
    super.dispose();
  }

  double _number(String value) => double.tryParse(value.trim()) ?? 0;

  Future<void> _chooseDate() async {
    final picked = await showDatePicker(
      context: context, initialDate: _deliveryDate,
      firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (picked != null) setState(() => _deliveryDate = picked);
  }

  Future<void> _addItem([OrderGarmentItem? existing]) async {
    final customer = CustomerStore.instance.find(_customerId ?? '');
    final result = await showModalBottomSheet<OrderGarmentItem>(
      context: context, isScrollControlled: true, backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(26))),
      builder: (_) => _GarmentItemSheet(customer: customer, item: existing),
    );
    if (result != null) setState(() {
      final index = _items.indexWhere((item) => item.id == result.id);
      if (index < 0) { _items.add(result); } else { _items[index] = result; }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    if (_customerId == null || _items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select a customer and add at least one garment.')));
      return;
    }
    final discount = _number(_discount.text);
    final advance = _number(_advance.text);
    final subtotal = _items.fold<double>(0, (sum, item) => sum + item.total);
    if (discount > subtotal || advance > subtotal - discount) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Discount or advance is higher than the order amount.')));
      return;
    }
    if (_editing) {
      OrderStore.instance.update(widget.order!, items: _items, deliveryDate: _deliveryDate,
        discount: discount, advance: advance, notes: _notes.text.trim(), referencePhoto: _photo.text.trim());
    } else {
      OrderStore.instance.create(customerId: _customerId!, items: _items, deliveryDate: _deliveryDate,
        discount: discount, advance: advance, notes: _notes.text.trim(), referencePhoto: _photo.text.trim());
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final customers = CustomerStore.instance.customers;
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Edit order' : 'Create order', style: const TextStyle(fontWeight: FontWeight.w900))),
      body: Form(key: _formKey, child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 30), children: [
        _heading('Customer', 'Choose who this order belongs to'),
        DropdownButtonFormField<String>(
          value: _customerId,
          decoration: const InputDecoration(labelText: 'Select customer'),
          items: customers.map((customer) => DropdownMenuItem(value: customer.id, child: Text(customer.name))).toList(),
          onChanged: _editing ? null : (value) => setState(() { _customerId = value; }),
          validator: (value) => value == null ? 'Please select a customer' : null,
        ),
        if (customers.isEmpty) const Padding(padding: EdgeInsets.only(top: 8), child: Text('Add a customer before creating an order.', style: TextStyle(color: AppColors.danger, fontSize: 11))),
        const SizedBox(height: 24),
        Row(children: [Expanded(child: _heading('Garment items', 'Add one or more garments')), TextButton.icon(onPressed: () => _addItem(), icon: const FaIcon(FontAwesomeIcons.plus, size: 12), label: const Text('Add item'))]),
        if (_items.isEmpty) _emptyItems() else ..._items.map((item) => _itemCard(item)),
        const SizedBox(height: 22),
        _heading('Pricing', 'Set order amount and advance collected'),
        Row(children: [
          Expanded(child: _moneyField('Discount', _discount)),
          const SizedBox(width: 10),
          Expanded(child: _moneyField('Advance received', _advance)),
        ]),
        const SizedBox(height: 12),
        _totalPreview(),
        const SizedBox(height: 22),
        _heading('Delivery', 'Choose the promised delivery date'),
        InkWell(onTap: _chooseDate, borderRadius: BorderRadius.circular(16), child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
          child: Row(children: [const FaIcon(FontAwesomeIcons.calendarDays, color: AppColors.brown, size: 16), const SizedBox(width: 12), Expanded(child: Text(_formatDate(_deliveryDate), style: const TextStyle(fontWeight: FontWeight.w800))), const FaIcon(FontAwesomeIcons.chevronDown, size: 12, color: AppColors.muted)]),
        )),
        const SizedBox(height: 22),
        _heading('Extra details', 'Keep design references and instructions together'),
        TextFormField(controller: _photo, decoration: const InputDecoration(labelText: 'Reference photo URL (optional)', prefixIcon: FaIcon(FontAwesomeIcons.image, size: 15))),
        const SizedBox(height: 11),
        TextFormField(controller: _notes, minLines: 3, maxLines: 5, decoration: const InputDecoration(labelText: 'Order notes / design instructions', alignLabelWithHint: true)),
        const SizedBox(height: 24),
        SizedBox(height: 54, child: ElevatedButton(onPressed: _save, child: Text(_editing ? 'Save changes' : 'Create order'))),
      ])),
    );
  }

  Widget _heading(String title, String subtitle) => Padding(padding: const EdgeInsets.only(bottom: 11), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
    const SizedBox(height: 3), Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
  ]));

  Widget _moneyField(String label, TextEditingController controller) => TextFormField(
    controller: controller, keyboardType: const TextInputType.numberWithOptions(decimal: true),
    decoration: InputDecoration(labelText: label, prefixText: '₹ '),
    onChanged: (_) => setState(() {}),
    validator: (value) => _number(value ?? '') < 0 ? 'Cannot be negative' : null,
  );

  Widget _emptyItems() => Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: AppColors.border)), child: const Center(child: Text('No garments added yet', style: TextStyle(color: AppColors.muted, fontSize: 12))));

  Widget _itemCard(OrderGarmentItem item) => Container(
    margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: AppColors.border)),
    child: Row(children: [
      Container(width: 40, height: 40, decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .5), borderRadius: BorderRadius.circular(12)), child: const FaIcon(FontAwesomeIcons.shirt, color: AppColors.brown, size: 16)),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(item.garment, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
        Text('Qty ${item.quantity}  •  ₹${item.unitPrice.toStringAsFixed(0)} each  •  ₹${item.total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
        if (item.measurementProfileId != null) const Text('Measurement linked', style: TextStyle(fontSize: 9, color: AppColors.olive, fontWeight: FontWeight.w700)),
      ])),
      IconButton(onPressed: () => _addItem(item), icon: const FaIcon(FontAwesomeIcons.penToSquare, size: 14, color: AppColors.brown)),
      IconButton(onPressed: () => setState(() => _items.removeWhere((entry) => entry.id == item.id)), icon: const FaIcon(FontAwesomeIcons.trashCan, size: 14, color: AppColors.danger)),
    ]),
  );

  Widget _totalPreview() {
    final subtotal = _items.fold<double>(0, (sum, item) => sum + item.total);
    final total = (subtotal - _number(_discount.text)).clamp(0, double.infinity).toDouble();
    return Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .35), borderRadius: BorderRadius.circular(16)), child: Column(children: [
      _priceRow('Subtotal', subtotal), _priceRow('Discount', _number(_discount.text)),
      const Divider(height: 18), _priceRow('Order total', total, strong: true),
      _priceRow('Balance after advance', (total - _number(_advance.text)).clamp(0, double.infinity).toDouble(), strong: true),
    ]));
  }

  Widget _priceRow(String label, double value, {bool strong = false}) => Padding(padding: const EdgeInsets.symmetric(vertical: 3), child: Row(children: [
    Expanded(child: Text(label, style: TextStyle(fontSize: 11, color: strong ? AppColors.deepBrown : AppColors.muted, fontWeight: strong ? FontWeight.w900 : FontWeight.w600))),
    Text('₹${value.toStringAsFixed(0)}', style: TextStyle(fontSize: 12, fontWeight: strong ? FontWeight.w900 : FontWeight.w700)),
  ]));

  String _formatDate(DateTime date) => '${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}';
  String _month(int month) => const ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][month - 1];
}

class _GarmentItemSheet extends StatefulWidget {
  const _GarmentItemSheet({required this.customer, this.item});
  final Customer? customer;
  final OrderGarmentItem? item;
  @override
  State<_GarmentItemSheet> createState() => _GarmentItemSheetState();
}

class _GarmentItemSheetState extends State<_GarmentItemSheet> {
  static const _garments = ['Shirt','Pant','Kurta','Suit','Blouse','Dress','Skirt','Other'];
  late String _garment;
  late TextEditingController _quantity;
  late TextEditingController _price;
  late TextEditingController _details;
  String? _measurementId;

  @override
  void initState() {
    super.initState();
    _garment = widget.item?.garment ?? _garments.first;
    _quantity = TextEditingController(text: (widget.item?.quantity ?? 1).toString());
    _price = TextEditingController(text: (widget.item?.unitPrice ?? 0).toStringAsFixed(0));
    _details = TextEditingController(text: widget.item?.designDetails ?? '');
    _measurementId = widget.item?.measurementProfileId;
  }

  @override
  void dispose() { _quantity.dispose(); _price.dispose(); _details.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final profiles = widget.customer?.measurements.where((profile) => profile.garment == _garment).toList() ?? <MeasurementProfile>[];
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 22, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Garment details', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(value: _garment, decoration: const InputDecoration(labelText: 'Garment type'), items: _garments.map((g) => DropdownMenuItem(value: g, child: Text(g))).toList(), onChanged: (v) => setState(() { _garment = v!; _measurementId = null; })),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(child: TextField(controller: _quantity, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity'))),
          const SizedBox(width: 10),
          Expanded(child: TextField(controller: _price, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Unit price (₹)'))),
        ]),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(value: _measurementId, decoration: const InputDecoration(labelText: 'Reuse measurement profile (optional)'), items: [
          const DropdownMenuItem<String>(value: null, child: Text('No linked profile')),
          ...profiles.map((profile) => DropdownMenuItem(value: profile.id, child: Text('${profile.garment} • ${profile.values.length} values • ${profile.createdAt.day}/${profile.createdAt.month}/${profile.createdAt.year}'))),
        ], onChanged: (value) => setState(() => _measurementId = value)),
        const SizedBox(height: 10),
        TextField(controller: _details, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: 'Design / fabric / fitting details', alignLabelWithHint: true)),
        const SizedBox(height: 18),
        SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: () {
          final qty = int.tryParse(_quantity.text) ?? 0;
          final price = double.tryParse(_price.text) ?? -1;
          if (qty < 1 || price < 0) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid quantity and price.')));
            return;
          }
          Navigator.pop(context, OrderGarmentItem(
            id: widget.item?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
            garment: _garment, quantity: qty, unitPrice: price,
            measurementProfileId: _measurementId, designDetails: _details.text.trim(),
          ));
        }, child: const Text('Save garment'))),
      ])),
    );
  }
}
