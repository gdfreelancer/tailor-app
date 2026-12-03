import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../measurements/screens/measurement_list_screen.dart';
import '../../measurements/screens/measurement_form_screen.dart';
import '../models/customer.dart';
import '../services/customer_store.dart';
import 'customer_form_screen.dart';
import '../../orders/services/order_store.dart';
import '../../orders/screens/order_details_screen.dart';
import '../../payments/services/payment_store.dart';
import '../../payments/screens/customer_ledger_screen.dart';

class CustomerDetailsScreen extends StatefulWidget {
  const CustomerDetailsScreen({super.key, required this.customerId});
  final String customerId;
  @override
  State<CustomerDetailsScreen> createState() => _CustomerDetailsScreenState();
}

class _CustomerDetailsScreenState extends State<CustomerDetailsScreen> {
  Customer? get _customer => CustomerStore.instance.find(widget.customerId);

  Future<void> _edit() async {
    final customer = _customer;
    if (customer == null) return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => CustomerFormScreen(customer: customer)));
    if (mounted) setState(() {});
  }

  Future<void> _addMeasurement() async {
    final customer = _customer;
    if (customer == null) return;
    await Navigator.push(context, MaterialPageRoute(builder: (_) => MeasurementFormScreen(customerId: customer.id)));
    if (mounted) setState(() {});
  }

  Future<void> _delete() async {
    final customer = _customer;
    if (customer == null) return;
    final confirm = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(22, 24, 22, 28),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Delete customer?', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 9),
          const Text('This removes the customer and their in-memory measurement profiles. Customers with order or payment history cannot be deleted, so financial records remain linked.', style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5)),
          const SizedBox(height: 20),
          Row(children: [
            Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel'))),
            const SizedBox(width: 10),
            Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger), onPressed: () => Navigator.pop(context, true), child: const Text('Delete'))),
          ]),
        ]),
      ),
    );
    if (confirm == true && mounted) {
      if (OrderStore.instance.forCustomer(customer.id).isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('This customer has order or payment history. Keep the customer record to preserve the ledger.')));
        return;
      }
      CustomerStore.instance.deleteCustomer(customer);
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final customer = _customer;
    if (customer == null) return const Scaffold(body: Center(child: Text('Customer not found')));
    return Scaffold(
      appBar: AppBar(title: const Text('Customer details', style: TextStyle(fontWeight: FontWeight.w900)), actions: [
        IconButton(onPressed: _edit, icon: const FaIcon(FontAwesomeIcons.penToSquare, size: 17, color: AppColors.brown)),
        IconButton(onPressed: _delete, icon: const FaIcon(FontAwesomeIcons.trashCan, size: 16, color: AppColors.danger)),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 30), children: [
        Container(padding: const EdgeInsets.all(19), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(22), border: Border.all(color: AppColors.border)), child: Column(children: [
          Container(width: 68, height: 68, alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .6), shape: BoxShape.circle), child: Text(customer.name[0].toUpperCase(), style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: AppColors.brown))),
          const SizedBox(height: 12),
          Text(customer.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
          const SizedBox(height: 5),
          Text(customer.id, style: const TextStyle(fontSize: 10, color: AppColors.muted, letterSpacing: 1)),
          const SizedBox(height: 16),
          const Divider(),
          _info(FontAwesomeIcons.phone, customer.phone),
          if (customer.email.isNotEmpty) _info(FontAwesomeIcons.envelope, customer.email),
          if (customer.address.isNotEmpty) _info(FontAwesomeIcons.locationDot, customer.address),
          if (customer.notes.isNotEmpty) _info(FontAwesomeIcons.noteSticky, customer.notes),
        ])),
        const SizedBox(height: 22),
        Row(children: [
          const Expanded(child: Text('Measurement profiles', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900))),
          Text('${customer.measurements.length} saved', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
        ]),
        const SizedBox(height: 12),
        AppButton(label: 'Add measurement profile', onPressed: _addMeasurement, icon: const FaIcon(FontAwesomeIcons.rulerCombined, size: 14, color: Colors.white)),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () async {
            await Navigator.push(context, MaterialPageRoute(builder: (_) => MeasurementListScreen(customerId: customer.id)));
            if (mounted) setState(() {});
          },
          icon: const FaIcon(FontAwesomeIcons.list, size: 14),
          label: const Text('View measurement history'),
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.brown, side: const BorderSide(color: AppColors.border), minimumSize: const Size.fromHeight(48)),
        ),
        const SizedBox(height: 22),
        Row(children: [
          const Expanded(child: Text('Order history', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900))),
          Text('${OrderStore.instance.forCustomer(customer.id).length} orders', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
        ]),
        const SizedBox(height: 9),
        if (OrderStore.instance.forCustomer(customer.id).isEmpty)
          _historyPlaceholder(FontAwesomeIcons.scissors, 'No orders yet', 'Orders created for this customer will appear here.')
        else
          ...OrderStore.instance.forCustomer(customer.id).map((order) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Material(color: AppColors.surface, borderRadius: BorderRadius.circular(15), child: InkWell(
              borderRadius: BorderRadius.circular(15),
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: order.id)));
                if (mounted) setState(() {});
              },
              child: Padding(padding: const EdgeInsets.all(13), child: Row(children: [
                const FaIcon(FontAwesomeIcons.scissors, color: AppColors.brown, size: 15),
                const SizedBox(width: 10),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(order.id, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900)),
                  Text(order.items.map((item) => item.garment).join(', '), style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                ])),
                Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                  Text('₹${order.total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
                  Text(order.status, style: const TextStyle(fontSize: 9, color: AppColors.olive)),
                ]),
              ])),
            )),
          )),
        const SizedBox(height: 18),
        Row(children: [
          const Expanded(child: Text('Payment history & ledger', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900))),
          TextButton(onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => CustomerLedgerScreen(customerId: customer.id))); if (mounted) setState(() {}); }, child: const Text('Open ledger')),
        ]),
        const SizedBox(height: 8),
        ...OrderStore.instance.forCustomer(customer.id).map((order) => Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: _historyPlaceholder(FontAwesomeIcons.wallet, 'Order ${order.id}', 'Advance ₹${order.advance.toStringAsFixed(0)}  •  Extra received ₹${order.additionalPaid.toStringAsFixed(0)}  •  Due ₹${PaymentStore.instance.balanceFor(order).toStringAsFixed(0)}'),
        )),
        if (OrderStore.instance.forCustomer(customer.id).isEmpty)
          _historyPlaceholder(FontAwesomeIcons.wallet, 'No payments yet', 'Payments and outstanding balances will appear here.'),
        if (customer.measurements.isEmpty) const Padding(padding: EdgeInsets.only(top: 25), child: Text('No measurement profiles added yet.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12))),
      ]),
    );
  }

  Widget _historyPlaceholder(FaIconData icon, String title, String description) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
    child: Row(children: [
      Container(width: 38, height: 38, decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12)), child: FaIcon(icon, size: 15, color: AppColors.muted)),
      const SizedBox(width: 11),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        Text(description, style: const TextStyle(fontSize: 10, color: AppColors.muted, height: 1.4)),
      ])),
    ]),
  );

  Widget _info(FaIconData icon, String value) => Padding(padding: const EdgeInsets.only(top: 12), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
    FaIcon(icon, size: 13, color: AppColors.muted),
    const SizedBox(width: 11),
    Expanded(child: Text(value, style: const TextStyle(fontSize: 12, color: AppColors.deepBrown))),
  ]));
}
