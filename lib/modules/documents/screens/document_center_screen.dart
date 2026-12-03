import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../orders/models/tailor_order.dart';
import '../../orders/services/order_store.dart';
import '../../customers/services/customer_store.dart';
import '../../payments/services/payment_store.dart';
import '../../measurements/models/measurement_profile.dart';
import 'document_preview_screen.dart';

enum TailorDocumentType { invoice, paymentReceipt, measurementSheet, workSheet }

class DocumentCenterScreen extends StatefulWidget {
  const DocumentCenterScreen({super.key});
  @override
  State<DocumentCenterScreen> createState() => _DocumentCenterScreenState();
}
class _DocumentCenterScreenState extends State<DocumentCenterScreen> {
  TailorOrder? _order;
  MeasurementProfile? _measurement;
  TailorDocumentType _type = TailorDocumentType.invoice;
  @override
  Widget build(BuildContext context) {
    final orders = OrderStore.instance.orders;
    final measurements = _order == null ? <MeasurementProfile>[] : CustomerStore.instance.find(_order!.customerId)?.measurements ?? [];
    return Scaffold(appBar: AppBar(title: const Text('Document center')), body: ListView(padding: const EdgeInsets.all(18), children: [
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .35), borderRadius: BorderRadius.circular(18)), child: const Text('Create a clean, shareable document from the order, payment and measurement records in this session.', style: TextStyle(fontSize: 12, height: 1.5))),
      const SizedBox(height: 20),
      const Text('Choose document', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
      const SizedBox(height: 9),
      ...[
        (TailorDocumentType.invoice, 'Order invoice', 'Order items, pricing, discount and balance', FontAwesomeIcons.fileInvoice),
        (TailorDocumentType.paymentReceipt, 'Payment receipt', 'Payment transaction details', FontAwesomeIcons.receipt),
        (TailorDocumentType.measurementSheet, 'Measurement sheet', 'Customer garment measurements', FontAwesomeIcons.rulerCombined),
        (TailorDocumentType.workSheet, 'Order work sheet', 'Garment specifications and stitching notes', FontAwesomeIcons.scissors),
      ].map((item) => RadioListTile<TailorDocumentType>(value: item.$1, groupValue: _type, onChanged: (v) => setState(() => _type = v!), title: Text(item.$2, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)), subtitle: Text(item.$3, style: const TextStyle(fontSize: 10)), secondary: FaIcon(item.$4, size: 17, color: AppColors.brown), activeColor: AppColors.brown, contentPadding: EdgeInsets.zero)),
      const SizedBox(height: 10),
      DropdownButtonFormField<TailorOrder>(value: _order, isExpanded: true, decoration: const InputDecoration(labelText: 'Select order', border: OutlineInputBorder()), items: orders.map((o) => DropdownMenuItem(value: o, child: Text('${o.id} • ${OrderStore.instance.customerName(o.customerId)}', overflow: TextOverflow.ellipsis))).toList(), onChanged: (v) => setState(() { _order = v; _measurement = null; })),
      if (_type == TailorDocumentType.measurementSheet) ...[
        const SizedBox(height: 12),
        DropdownButtonFormField<MeasurementProfile>(value: _measurement, isExpanded: true, decoration: const InputDecoration(labelText: 'Measurement profile', border: OutlineInputBorder()), items: measurements.map((m) => DropdownMenuItem(value: m, child: Text('${m.garment} • ${m.createdAt.day}/${m.createdAt.month}/${m.createdAt.year}'))).toList(), onChanged: (v) => setState(() => _measurement = v)),
      ],
      const SizedBox(height: 20),
      FilledButton.icon(onPressed: _canPreview ? _preview : null, icon: const FaIcon(FontAwesomeIcons.eye, size: 15), label: const Text('Preview document')),
      const SizedBox(height: 8),
      Text('Documents are generated on this device. No cloud upload or business-data storage is used.', style: TextStyle(color: AppColors.muted, fontSize: 10)),
    ]));
  }
  bool get _canPreview => _order != null && (_type != TailorDocumentType.measurementSheet || _measurement != null);
  void _preview() => Navigator.push(context, MaterialPageRoute(builder: (_) => DocumentPreviewScreen(type: _type, order: _order!, measurement: _measurement)));
}
