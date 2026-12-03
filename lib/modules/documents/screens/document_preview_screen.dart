import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../orders/models/tailor_order.dart';
import '../../orders/services/order_store.dart';
import '../../payments/services/payment_store.dart';
import '../../payments/models/payment_transaction.dart';
import '../../measurements/models/measurement_profile.dart';
import 'document_center_screen.dart';
import '../services/document_export_service.dart';

class DocumentPreviewScreen extends StatelessWidget {
  const DocumentPreviewScreen({super.key, required this.type, required this.order, this.measurement});
  final TailorDocumentType type;
  final TailorOrder order;
  final MeasurementProfile? measurement;
  String get title => switch (type) { TailorDocumentType.invoice => 'Order invoice', TailorDocumentType.paymentReceipt => 'Payment receipt', TailorDocumentType.measurementSheet => 'Measurement sheet', TailorDocumentType.workSheet => 'Order work sheet' };
  List<List<String>> get rows {
    final customer = OrderStore.instance.customerName(order.customerId);
    switch (type) {
      case TailorDocumentType.invoice:
        return [['Order', order.id], ['Customer', customer], ['Created', order.createdAt.toString().split(' ').first], ...order.items.map((i) => [i.garment, '${i.quantity} × ₹${i.unitPrice.toStringAsFixed(2)}', '₹${i.total.toStringAsFixed(2)}']), ['Subtotal', '₹${order.subtotal.toStringAsFixed(2)}'], ['Discount', '₹${order.discount.toStringAsFixed(2)}'], ['Total', '₹${order.total.toStringAsFixed(2)}'], ['Advance + payments', '₹${(order.advance + order.additionalPaid).toStringAsFixed(2)}'], ['Balance', '₹${order.balance.toStringAsFixed(2)}'], ['Delivery', order.deliveryDate.toString().split(' ').first]];
      case TailorDocumentType.paymentReceipt:
        final tx = PaymentStore.instance.forOrder(order.id);
        return [['Order', order.id], ['Customer', customer], ...tx.map((p) => [p.id, '${p.type == PaymentType.refund ? 'Refund' : 'Collection'} • ${p.method}', '₹${p.amount.toStringAsFixed(2)}', p.date.toString().split(' ').first]), ['Current balance', '₹${order.balance.toStringAsFixed(2)}']];
      case TailorDocumentType.measurementSheet:
        final m = measurement!;
        return [['Customer', customer], ['Garment', m.garment], ['Unit', m.unit], ...m.values.entries.map((e) => [e.key, '${e.value} ${m.unit}']), ['Notes', m.notes]];
      case TailorDocumentType.workSheet:
        return [['Order', order.id], ['Customer', customer], ['Status', order.status], ['Delivery date', order.deliveryDate.toString().split(' ').first], ...order.items.map((i) => [i.garment, 'Qty: ${i.quantity}', i.designDetails]), ['Order instructions', order.notes]];
    }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Document preview')), body: ListView(padding: const EdgeInsets.all(18), children: [
    Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('TAILOR WALA', style: TextStyle(color: AppColors.brown, fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w900)),
      const SizedBox(height: 12), Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
      const SizedBox(height: 5), Text('Generated ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}', style: const TextStyle(color: AppColors.muted, fontSize: 10)),
      const Divider(height: 26),
      ...rows.map((r) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: Text(r.first, style: const TextStyle(color: AppColors.muted, fontSize: 11))), const SizedBox(width: 10), Expanded(flex: 2, child: Text(r.skip(1).where((v) => v.isNotEmpty).join(' • '), textAlign: TextAlign.end, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700)))]))),
      const Divider(height: 26), const Center(child: Text('Thank you for choosing us!', style: TextStyle(color: AppColors.brown, fontSize: 11, fontWeight: FontWeight.w800))),
    ])),
    const SizedBox(height: 16),
    FilledButton.icon(onPressed: () => DocumentExportService.sharePdf(title: title, rows: [['Field', 'Details'], ...rows]), icon: const FaIcon(FontAwesomeIcons.shareNodes, size: 15), label: const Text('Export / Share PDF')),
    const SizedBox(height: 8),
    OutlinedButton.icon(onPressed: () => DocumentExportService.printPdf(title: title, rows: [['Field', 'Details'], ...rows]), icon: const FaIcon(FontAwesomeIcons.print, size: 15), label: const Text('Print document')),
  ]));
}
