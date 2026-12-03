import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../customers/services/customer_store.dart';
import '../models/tailor_order.dart';
import '../services/order_store.dart';
import 'order_form_screen.dart';

class OrderDetailsScreen extends StatefulWidget {
  const OrderDetailsScreen({super.key, required this.orderId});
  final String orderId;
  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  TailorOrder? get _order => OrderStore.instance.find(widget.orderId);

  Future<void> _edit() async {
    final order = _order;
    if (order == null) return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => OrderFormScreen(order: order)));
    if (mounted) setState(() {});
  }

  Future<void> _changeStatus() async {
    final order = _order;
    if (order == null) return;
    String status = order.status;
    final note = TextEditingController();
    final result = await showModalBottomSheet<String>(
      context: context, isScrollControlled: true, backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => StatefulBuilder(builder: (context, update) => Padding(
        padding: EdgeInsets.fromLTRB(20, 22, 20, MediaQuery.of(context).viewInsets.bottom + 24),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Update order status', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(value: status, decoration: const InputDecoration(labelText: 'New status'), items: orderStatuses.map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(), onChanged: (value) => update(() => status = value!)),
          const SizedBox(height: 10),
          TextField(controller: note, decoration: const InputDecoration(labelText: 'Timeline note (optional)')),
          const SizedBox(height: 16),
          SizedBox(width: double.infinity, height: 50, child: ElevatedButton(onPressed: () => Navigator.pop(context, status), child: const Text('Update status'))),
        ]),
      )),
    );
    if (result != null) {
      OrderStore.instance.updateStatus(order, result, note: note.text.trim());
      if (mounted) setState(() {});
    }
    note.dispose();
  }

  Future<void> _delete() async {
    final order = _order;
    if (order == null) return;
    final confirm = await showModalBottomSheet<bool>(
      context: context, backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(padding: const EdgeInsets.fromLTRB(22, 24, 22, 28), child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Delete this order?', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8), const Text('This removes the order and its timeline from the current app session.', style: TextStyle(fontSize: 12, color: AppColors.muted)),
        const SizedBox(height: 18), Row(children: [
          Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep order'))),
          const SizedBox(width: 10),
          Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger), onPressed: () => Navigator.pop(context, true), child: const Text('Delete'))),
        ]),
      ])),
    );
    if (confirm == true && mounted) {
      OrderStore.instance.delete(order);
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    if (order == null) return const Scaffold(body: Center(child: Text('Order not found')));
    final customer = CustomerStore.instance.find(order.customerId);
    return Scaffold(
      appBar: AppBar(title: const Text('Order details', style: TextStyle(fontWeight: FontWeight.w900)), actions: [
        IconButton(onPressed: _edit, icon: const Icon(FontAwesomeIcons.penToSquare, size: 16, color: AppColors.brown)),
        IconButton(onPressed: _delete, icon: const Icon(FontAwesomeIcons.trashCan, size: 15, color: AppColors.danger)),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 5, 20, 32), children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(gradient: const LinearGradient(colors: [AppColors.deepBrown, AppColors.brown]), borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(order.id, style: const TextStyle(color: Color(0xFFEAD9C8), fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w800)),
          const SizedBox(height: 9),
          Text(customer?.name ?? 'Unknown customer', style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(customer?.phone ?? '', style: const TextStyle(color: Color(0xFFF0E3D8), fontSize: 11)),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _heroValue('Order total', '₹${order.total.toStringAsFixed(0)}')),
            Expanded(child: _heroValue('Balance due', '₹${order.balance.toStringAsFixed(0)}')),
          ]),
        ])),
        const SizedBox(height: 16),
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Current status', style: TextStyle(fontSize: 10, color: AppColors.muted)),
            const SizedBox(height: 4), Text(order.status, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
          ])),
          OutlinedButton.icon(onPressed: _changeStatus, icon: const Icon(FontAwesomeIcons.arrowsRotate, size: 12), label: const Text('Update')),
        ]),
        const SizedBox(height: 18),
        _section('Garment items'),
        ...order.items.map((item) => Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(item.garment, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900))), Text('₹${item.total.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w900))]),
          const SizedBox(height: 4),
          Text('Quantity: ${item.quantity}  •  Unit price: ₹${item.unitPrice.toStringAsFixed(0)}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
          if (item.measurementProfileId != null) ...[
            const SizedBox(height: 4), const Text('Measurement profile linked', style: TextStyle(fontSize: 10, color: AppColors.olive, fontWeight: FontWeight.w700)),
          ],
          if (item.designDetails.isNotEmpty) ...[const SizedBox(height: 7), Text(item.designDetails, style: const TextStyle(fontSize: 11, height: 1.4))],
        ]))),
        _section('Payment summary'),
        _summaryRow('Subtotal', order.subtotal),
        _summaryRow('Discount', order.discount),
        _summaryRow('Order total', order.total, strong: true),
        _summaryRow('Advance received', order.advance),
        _summaryRow('Balance due', order.balance, strong: true),
        const SizedBox(height: 18),
        _section('Delivery date'),
        _infoTile(FontAwesomeIcons.calendarDays, _date(order.deliveryDate)),
        if (order.notes.isNotEmpty) ...[
          const SizedBox(height: 18), _section('Order notes'),
          _infoTile(FontAwesomeIcons.noteSticky, order.notes),
        ],
        if (order.referencePhoto.isNotEmpty) ...[
          const SizedBox(height: 18), _section('Reference photo'),
          if (Uri.tryParse(order.referencePhoto)?.hasAbsolutePath == true && (order.referencePhoto.startsWith('http://') || order.referencePhoto.startsWith('https://')))
            ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(order.referencePhoto, height: 190, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => _infoTile(FontAwesomeIcons.image, order.referencePhoto)))
          else _infoTile(FontAwesomeIcons.image, order.referencePhoto),
        ],
        const SizedBox(height: 20),
        Row(children: [Expanded(child: _section('Status timeline')), TextButton.icon(onPressed: _changeStatus, icon: const Icon(FontAwesomeIcons.plus, size: 11), label: const Text('Add update'))]),
        ...order.timeline.map((entry) => _timelineEntry(entry)),
        const SizedBox(height: 18),
        SizedBox(height: 52, child: OutlinedButton.icon(onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => _ReceiptPreview(order: order))), icon: const Icon(FontAwesomeIcons.receipt, size: 14), label: const Text('Preview receipt'))),
      ]),
    );
  }

  Widget _heroValue(String label, String value) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(label, style: const TextStyle(color: Color(0xFFEAD9C8), fontSize: 10)),
    const SizedBox(height: 4), Text(value, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
  ]);
  Widget _section(String title) => Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)));
  Widget _summaryRow(String label, double value, {bool strong = false}) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [
    Expanded(child: Text(label, style: TextStyle(fontSize: 11, color: AppColors.muted, fontWeight: strong ? FontWeight.w900 : FontWeight.w600))),
    Text('₹${value.toStringAsFixed(0)}', style: TextStyle(fontSize: 12, fontWeight: strong ? FontWeight.w900 : FontWeight.w700)),
  ]));
  Widget _infoTile(IconData icon, String value) => Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(15), border: Border.all(color: AppColors.border)), child: Row(children: [Icon(icon, size: 14, color: AppColors.brown), const SizedBox(width: 10), Expanded(child: Text(value, style: const TextStyle(fontSize: 11, height: 1.4)))]));
  Widget _timelineEntry(OrderStatusEntry entry) => Padding(padding: const EdgeInsets.only(bottom: 14), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Container(width: 10, height: 10, margin: const EdgeInsets.only(top: 4), decoration: const BoxDecoration(color: AppColors.brown, shape: BoxShape.circle)),
    const SizedBox(width: 12),
    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(entry.status, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
      Text('${_date(entry.at)}  •  ${entry.at.hour.toString().padLeft(2,'0')}:${entry.at.minute.toString().padLeft(2,'0')}', style: const TextStyle(fontSize: 9, color: AppColors.muted)),
      if (entry.note.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 3), child: Text(entry.note, style: const TextStyle(fontSize: 10, color: AppColors.deepBrown))),
    ])),
  ]));
  String _date(DateTime date) => '${date.day.toString().padLeft(2,'0')}/${date.month.toString().padLeft(2,'0')}/${date.year}';
}

class _ReceiptPreview extends StatelessWidget {
  const _ReceiptPreview({required this.order});
  final TailorOrder order;
  @override
  Widget build(BuildContext context) {
    final customer = CustomerStore.instance.find(order.customerId);
    return Scaffold(appBar: AppBar(title: const Text('Receipt preview', style: TextStyle(fontWeight: FontWeight.w900))), body: ListView(padding: const EdgeInsets.all(20), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Center(child: Column(children: [
          Icon(FontAwesomeIcons.scissors, size: 25, color: AppColors.brown),
          SizedBox(height: 8), Text('TAILOR WALA', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, letterSpacing: 2)),
          Text('ORDER RECEIPT', style: TextStyle(fontSize: 9, color: AppColors.muted, letterSpacing: 1.5)),
        ])),
        const Divider(height: 30),
        Text('Receipt: ${order.id}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
        Text('Customer: ${customer?.name ?? 'Unknown'}', style: const TextStyle(fontSize: 11)),
        Text('Phone: ${customer?.phone ?? '-'}', style: const TextStyle(fontSize: 11)),
        Text('Delivery: ${order.deliveryDate.day}/${order.deliveryDate.month}/${order.deliveryDate.year}', style: const TextStyle(fontSize: 11)),
        const Divider(height: 28),
        ...order.items.map((item) => Padding(padding: const EdgeInsets.symmetric(vertical: 6), child: Row(children: [
          Expanded(child: Text('${item.garment} × ${item.quantity}', style: const TextStyle(fontSize: 11))),
          Text('₹${item.total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800)),
        ]))),
        const Divider(height: 24),
        _receiptRow('Subtotal', order.subtotal),
        _receiptRow('Discount', order.discount),
        _receiptRow('Total', order.total, bold: true),
        _receiptRow('Advance', order.advance),
        _receiptRow('Balance due', order.balance, bold: true),
        const Divider(height: 28),
        const Center(child: Text('Thank you for choosing us!', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.brown))),
      ])),
      const SizedBox(height: 12),
      const Text('Preview only — receipt export and printing are not part of this phase.', textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: AppColors.muted)),
    ]));
  }
  Widget _receiptRow(String label, double value, {bool bold = false}) => Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: Row(children: [
    Expanded(child: Text(label, style: TextStyle(fontSize: 11, fontWeight: bold ? FontWeight.w900 : FontWeight.w500))),
    Text('₹${value.toStringAsFixed(0)}', style: TextStyle(fontSize: 11, fontWeight: bold ? FontWeight.w900 : FontWeight.w600)),
  ]));
}
