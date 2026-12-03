import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../customers/services/customer_store.dart';
import '../models/tailor_order.dart';
import '../services/order_store.dart';
import 'order_form_screen.dart';
import 'order_details_screen.dart';

class OrderListScreen extends StatefulWidget {
  const OrderListScreen({super.key});
  @override
  State<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends State<OrderListScreen> {
  final _search = TextEditingController();
  String _filter = 'All';
  String _dateFilter = 'Any date';
  @override
  void dispose() { _search.dispose(); super.dispose(); }

  List<TailorOrder> get _filtered {
    final query = _search.text.trim().toLowerCase();
    return OrderStore.instance.orders.where((order) {
      final customer = OrderStore.instance.customerName(order.customerId).toLowerCase();
      final matches = order.id.toLowerCase().contains(query) || customer.contains(query) ||
          order.items.any((item) => item.garment.toLowerCase().contains(query));
      final date = DateTime(order.deliveryDate.year, order.deliveryDate.month, order.deliveryDate.day);
      final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
      final dateMatches = _dateFilter == 'Any date' ||
          (_dateFilter == 'Due today' && date == today) ||
          (_dateFilter == 'Overdue' && date.isBefore(today) && order.status != 'Delivered' && order.status != 'Cancelled') ||
          (_dateFilter == 'Next 7 days' && !date.isBefore(today) && date.isBefore(today.add(const Duration(days: 7))));
      return matches && (_filter == 'All' || order.status == _filter) && dateMatches;
    }).toList();
  }

  Future<void> _add() async {
    if (CustomerStore.instance.customers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add a customer before creating an order.')));
      return;
    }
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderFormScreen()));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Orders', style: TextStyle(fontWeight: FontWeight.w900)), actions: [
      Padding(padding: const EdgeInsets.only(right: 18), child: Center(child: Text('${OrderStore.instance.orders.length} total', style: const TextStyle(fontSize: 11, color: AppColors.muted)))),
    ]),
    floatingActionButton: FloatingActionButton.extended(onPressed: _add, backgroundColor: AppColors.brown, foregroundColor: Colors.white, icon: const FaIcon(FontAwesomeIcons.plus, size: 14), label: const Text('New order')),
    body: Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 13), child: TextField(
        controller: _search, onChanged: (_) => setState(() {}),
        decoration: InputDecoration(hintText: 'Search order, customer or garment', prefixIcon: const FaIcon(FontAwesomeIcons.magnifyingGlass, size: 14), suffixIcon: _search.text.isEmpty ? null : IconButton(onPressed: () { _search.clear(); setState(() {}); }, icon: const FaIcon(FontAwesomeIcons.xmark, size: 14))),
      )),
      SizedBox(height: 42, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
        'All', ...orderStatuses
      ].map((status) => Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(
        label: Text(status, style: const TextStyle(fontSize: 10)), selected: _filter == status,
        onSelected: (_) => setState(() => _filter = status), selectedColor: AppColors.sand,
        side: BorderSide(color: _filter == status ? AppColors.brown : AppColors.border),
      ))).toList())),
      const SizedBox(height: 7),
      SizedBox(height: 38, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: [
        'Any date', 'Due today', 'Next 7 days', 'Overdue'
      ].map((value) => Padding(padding: const EdgeInsets.only(right: 7), child: ChoiceChip(
        label: Text(value, style: const TextStyle(fontSize: 10)), selected: _dateFilter == value,
        onSelected: (_) => setState(() => _dateFilter = value), selectedColor: AppColors.sand,
        side: BorderSide(color: _dateFilter == value ? AppColors.brown : AppColors.border),
      ))).toList())),
      const SizedBox(height: 8),
      Expanded(child: _filtered.isEmpty
        ? Center(child: Padding(padding: const EdgeInsets.all(30), child: Column(mainAxisSize: MainAxisSize.min, children: [
            const FaIcon(FontAwesomeIcons.clipboardList, size: 34, color: AppColors.taupe),
            const SizedBox(height: 13),
            Text(_search.text.isEmpty && _filter == 'All' ? 'No orders yet' : 'No matching orders', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900)),
            const SizedBox(height: 6),
            const Text('Create an order to track garments, fittings and delivery.', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, color: AppColors.muted)),
            if (_search.text.isEmpty && _filter == 'All') ...[const SizedBox(height: 16), OutlinedButton.icon(onPressed: _add, icon: const FaIcon(FontAwesomeIcons.plus, size: 12), label: const Text('Create first order'))],
          ])))
        : ListView.separated(padding: const EdgeInsets.fromLTRB(20, 4, 20, 100), itemCount: _filtered.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final order = _filtered[index];
            return Material(color: AppColors.surface, borderRadius: BorderRadius.circular(18), child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () async {
                await Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: order.id)));
                if (mounted) setState(() {});
              },
              child: Padding(padding: const EdgeInsets.all(15), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Expanded(child: Text(order.id, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.brown))),
                  _statusChip(order.status),
                ]),
                const SizedBox(height: 8),
                Text(OrderStore.instance.customerName(order.customerId), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Text(order.items.map((item) => '${item.garment} × ${item.quantity}').join('  •  '), maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                const SizedBox(height: 12),
                Row(children: [
                  const FaIcon(FontAwesomeIcons.calendarDays, size: 11, color: AppColors.muted),
                  const SizedBox(width: 5),
                  Text('Due ${_date(order.deliveryDate)}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                  const Spacer(),
                  Text('₹${order.total.toStringAsFixed(0)}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900)),
                  const SizedBox(width: 10),
                  const FaIcon(FontAwesomeIcons.chevronRight, size: 11, color: AppColors.taupe),
                ]),
              ])),
            ));
          })),
    ]),
  );

  Widget _statusChip(String status) => Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: _statusColor(status).withValues(alpha: .12), borderRadius: BorderRadius.circular(20)), child: Text(status, style: TextStyle(fontSize: 9, color: _statusColor(status), fontWeight: FontWeight.w800)));
  Color _statusColor(String status) {
    if (status == 'Delivered') return AppColors.success;
    if (status == 'Cancelled') return AppColors.danger;
    if (status == 'Ready for Delivery') return AppColors.olive;
    return AppColors.brown;
  }
  String _date(DateTime date) => '${date.day.toString().padLeft(2,'0')}/${date.month.toString().padLeft(2,'0')}/${date.year}';
}
