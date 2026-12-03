import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../models/tailor_order.dart';
import '../../customers/services/customer_store.dart';

class OrderReceiptPreviewScreen extends StatelessWidget {
  const OrderReceiptPreviewScreen({super.key, required this.order});
  final TailorOrder order;
  @override
  Widget build(BuildContext context) {
    final customer = CustomerStore.instance.find(order.customerId);
    return Scaffold(appBar: AppBar(title: const Text('Receipt preview', style: TextStyle(fontWeight: FontWeight.w900))), body: ListView(padding: const EdgeInsets.all(20), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: AppColors.border)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Center(child: Column(children: [
          FaIcon(FontAwesomeIcons.scissors, size: 25, color: AppColors.brown),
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
