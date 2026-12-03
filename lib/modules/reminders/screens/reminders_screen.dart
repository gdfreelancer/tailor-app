import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../orders/services/order_store.dart';
import '../../payments/services/payment_store.dart';
import '../models/shop_reminder.dart';
import '../services/reminder_store.dart';
import 'reminder_form_screen.dart';
import '../../orders/screens/order_details_screen.dart';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});
  @override State<RemindersScreen> createState() => _RemindersScreenState();
}
class _RemindersScreenState extends State<RemindersScreen> {
  bool _deliveryEnabled = true, _paymentEnabled = true, _loaded = false;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final p = PreferencesService();
    final d = await p.read<bool>('deliveryReminder'), pay = await p.read<bool>('paymentReminder');
    if (!mounted) return;
    setState(() { _deliveryEnabled = d ?? true; _paymentEnabled = pay ?? true; _loaded = true; });
  }
  DateTime _day(DateTime d) => DateTime(d.year,d.month,d.day);
  String _date(DateTime d) => '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';
  String _money(double n) => '₹${n.toStringAsFixed(0)}';
  @override Widget build(BuildContext context) {
    final today = _day(DateTime.now());
    final orders = OrderStore.instance.orders.where((o) => o.status != 'Delivered' && o.status != 'Cancelled').toList();
    final overdue = _deliveryEnabled ? orders.where((o) => _day(o.deliveryDate).isBefore(today)).toList() : [];
    final upcoming = _deliveryEnabled ? orders.where((o) => !_day(o.deliveryDate).isBefore(today)).toList() : [];
    final pending = _paymentEnabled ? orders.where((o) => PaymentStore.instance.balanceFor(o) > 0).toList() : [];
    final custom = ReminderStore.instance.items;
    return Scaffold(
      appBar: AppBar(title: const Text('Reminders', style: TextStyle(fontWeight: FontWeight.w900)), actions: [IconButton(onPressed: _openForm, icon: const FaIcon(FontAwesomeIcons.plus, size: 16, color: AppColors.brown))]),
      floatingActionButton: FloatingActionButton.extended(onPressed: _openForm, backgroundColor: AppColors.brown, foregroundColor: Colors.white, icon: const FaIcon(FontAwesomeIcons.bell, size: 14), label: const Text('Add reminder')),
      body: !_loaded ? const Center(child: CircularProgressIndicator()) : ListView(padding: const EdgeInsets.fromLTRB(18,8,18,100), children: [
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.deepBrown, borderRadius: BorderRadius.circular(19)), child: Row(children: [
          const FaIcon(FontAwesomeIcons.bell, color: Color(0xFFEAD6C2), size: 22), const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Stay on top of your shop day', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14)),
            Text('${overdue.length} overdue • ${upcoming.length} upcoming • ${pending.length} pending payments', style: const TextStyle(color: Color(0xFFEAD6C2), fontSize: 10)),
          ])),
        ])),
        const SizedBox(height: 18),
        const Text('REMINDER PREFERENCES', style: TextStyle(fontSize: 10, letterSpacing: 1.3, color: AppColors.muted, fontWeight: FontWeight.w900)),
        SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, activeColor: AppColors.olive, title: const Text('Delivery reminders', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)), subtitle: const Text('Upcoming and overdue order deliveries', style: TextStyle(fontSize: 10, color: AppColors.muted)), value: _deliveryEnabled, onChanged: (v) async { setState(() => _deliveryEnabled = v); await PreferencesService().saveAll({'deliveryReminder':v}); }),
        SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, activeColor: AppColors.olive, title: const Text('Payment reminders', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800)), subtitle: const Text('Orders with an outstanding balance', style: TextStyle(fontSize: 10, color: AppColors.muted)), value: _paymentEnabled, onChanged: (v) async { setState(() => _paymentEnabled = v); await PreferencesService().saveAll({'paymentReminder':v}); }),
        const SizedBox(height: 12),
        _heading('Overdue deliveries', overdue.length, AppColors.danger),
        if (overdue.isEmpty) _empty('No overdue deliveries') else ...overdue.map((o) => _orderTile(o, 'Overdue • ${_date(o.deliveryDate)}', AppColors.danger)),
        const SizedBox(height: 14),
        _heading('Upcoming deliveries', upcoming.length, AppColors.olive),
        if (upcoming.isEmpty) _empty('No upcoming deliveries') else ...upcoming.map((o) => _orderTile(o, 'Delivery • ${_date(o.deliveryDate)}', AppColors.olive)),
        const SizedBox(height: 14),
        _heading('Pending payments', pending.length, AppColors.brown),
        if (pending.isEmpty) _empty('No pending balances') else ...pending.map((o) => _orderTile(o, 'Balance due • ${_money(PaymentStore.instance.balanceFor(o))}', AppColors.brown)),
        const SizedBox(height: 14),
        _heading('My reminders', custom.where((r) => !r.isCompleted).length, AppColors.deepBrown),
        if (custom.isEmpty) _empty('Add personal reminders for calls, fittings or shop tasks') else ...custom.map(_customTile),
        const SizedBox(height: 12),
        _heading('Completed', custom.where((r) => r.isCompleted).length, AppColors.muted),
        ...custom.where((r) => r.isCompleted).map(_customTile),
        const SizedBox(height: 12),
        const Text('Delivery and payment alerts are generated from current order records. Personal reminders remain in memory and reset when the app process restarts. This screen does not send background or system notifications.', style: TextStyle(fontSize: 10, color: AppColors.muted, height: 1.5)),
      ]),
    );
  }
  Future<void> _openForm() async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const ReminderFormScreen())); if (mounted) setState(() {}); }
  Widget _heading(String title, int count, Color color) => Padding(padding: const EdgeInsets.only(bottom: 8), child: Row(children: [Expanded(child: Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900))), Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4), decoration: BoxDecoration(color: color.withValues(alpha:.12), borderRadius: BorderRadius.circular(20)), child: Text(count.toString(), style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900)))]));
  Widget _empty(String text) => Container(margin: const EdgeInsets.only(bottom: 4), padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14)), child: Text(text, style: const TextStyle(fontSize: 11, color: AppColors.muted)));
  Widget _orderTile(dynamic order, String subtitle, Color color) => Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)), child: ListTile(
    dense: true, leading: FaIcon(FontAwesomeIcons.scissors, color: color, size: 15), title: Text(OrderStore.instance.customerName(order.customerId), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)), subtitle: Text('${order.id} • $subtitle', style: const TextStyle(fontSize: 10)), trailing: const FaIcon(FontAwesomeIcons.chevronRight, size: 11),
    onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => OrderDetailsScreen(orderId: order.id))); if (mounted) setState(() {}); },
  ));
  Widget _customTile(ShopReminder reminder) => Container(margin: const EdgeInsets.only(bottom: 8), decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)), child: ListTile(
    dense: true, leading: FaIcon(reminder.isCompleted ? FontAwesomeIcons.circleCheck : FontAwesomeIcons.bell, color: reminder.isCompleted ? AppColors.olive : AppColors.brown, size: 15),
    title: Text(reminder.title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, decoration: reminder.isCompleted ? TextDecoration.lineThrough : null)),
    subtitle: Text('${_date(reminder.dueAt)} • ${TimeOfDay.fromDateTime(reminder.dueAt).format(context)}${reminder.note.isEmpty ? '' : ' • ${reminder.note}'}', maxLines: 2, style: const TextStyle(fontSize: 10)),
    trailing: PopupMenuButton<String>(onSelected: (v) { setState(() { if (v == 'toggle') ReminderStore.instance.toggle(reminder); if (v == 'delete') ReminderStore.instance.delete(reminder); }); }, itemBuilder: (_) => [PopupMenuItem(value: 'toggle', child: Text(reminder.isCompleted ? 'Reopen' : 'Mark complete')), const PopupMenuItem(value: 'delete', child: Text('Delete'))]),
  ));
}
