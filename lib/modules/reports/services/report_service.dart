import '../../customers/services/customer_store.dart';
import '../../expenses/services/expense_store.dart';
import '../../inventory/services/inventory_store.dart';
import '../../orders/models/tailor_order.dart';
import '../../orders/services/order_store.dart';
import '../../payments/models/payment_transaction.dart';
import '../../payments/services/payment_store.dart';
import '../../staff/services/staff_store.dart';
import '../models/report_filter.dart';

enum ReportKind { sales, collections, pending, orders, deliveries, customers, expenses, profitLoss, inventory, staff }

class ReportRow {
  const ReportRow(this.title, this.value, {this.subtitle = ''});
  final String title;
  final String value;
  final String subtitle;
}

class ReportData {
  const ReportData({required this.title, required this.summary, required this.rows, required this.columns, required this.csvRows});
  final String title;
  final String summary;
  final List<ReportRow> rows;
  final List<String> columns;
  final List<List<String>> csvRows;
}

class ReportService {
  ReportService._();
  static final ReportService instance = ReportService._();
  List<TailorOrder> _orders(ReportFilter f) {
    final b = f.bounds();
    return OrderStore.instance.orders.where((o) => b.contains(o.createdAt)).toList();
  }
  String _money(double v) => '₹${v.toStringAsFixed(2)}';
  ReportData build(ReportKind kind, ReportFilter filter) {
    final bounds = filter.bounds();
    final orders = _orders(filter);
    final payments = PaymentStore.instance.transactions.where((p) => bounds.contains(p.date)).toList();
    final expenses = ExpenseStore.instance.expenses.where((e) => bounds.contains(e.date)).toList();
    final customers = CustomerStore.instance.customers.where((c) => bounds.contains(c.createdAt)).toList();
    final allOrders = OrderStore.instance.orders;
    final List<ReportRow> rows = [];
    final List<List<String>> csv = [];
    List<String> columns = [];
    String title = '';
    String summary = '';
    switch (kind) {
      case ReportKind.sales:
        title = 'Sales report'; columns = ['Order ID','Customer','Created','Status','Order total'];
        final total = orders.fold<double>(0, (s, o) => s + o.total);
        summary = _money(total);
        for (final o in orders) { rows.add(ReportRow(o.id, _money(o.total), subtitle: '${OrderStore.instance.customerName(o.customerId)} • ${o.status}')); csv.add([o.id, OrderStore.instance.customerName(o.customerId), o.createdAt.toIso8601String(), o.status, o.total.toStringAsFixed(2)]); }
        break;
      case ReportKind.collections:
        title = 'Collection report'; columns = ['Transaction ID','Order ID','Customer ID','Date','Type','Method','Amount'];
        final total = payments.where((p) => p.type == PaymentType.collection).fold<double>(0, (s, p) => s + p.amount);
        summary = _money(total);
        for (final p in payments) { rows.add(ReportRow(p.id, '${p.type == PaymentType.refund ? '-' : ''}${_money(p.amount)}', subtitle: '${p.method} • ${p.orderId}')); csv.add([p.id, p.orderId, p.customerId, p.date.toIso8601String(), p.type.name, p.method, p.amount.toStringAsFixed(2)]); }
        break;
      case ReportKind.pending:
        title = 'Pending balance report'; columns = ['Order ID','Customer','Delivery date','Balance'];
        final pending = orders.where((o) => o.balance > 0 && o.status != 'Cancelled').toList();
        final total = pending.fold<double>(0, (s, o) => s + o.balance);
        summary = _money(total);
        for (final o in pending) { rows.add(ReportRow(o.id, _money(o.balance), subtitle: '${OrderStore.instance.customerName(o.customerId)} • Due ${o.deliveryDate.day}/${o.deliveryDate.month}/${o.deliveryDate.year}')); csv.add([o.id, OrderStore.instance.customerName(o.customerId), o.deliveryDate.toIso8601String(), o.balance.toStringAsFixed(2)]); }
        break;
      case ReportKind.orders:
        title = 'Order status report'; columns = ['Status','Count'];
        summary = '${orders.length} orders';
        for (final status in orderStatuses) { final count = orders.where((o) => o.status == status).length; rows.add(ReportRow(status, count.toString(), subtitle: 'Orders in this status')); csv.add([status, count.toString()]); }
        break;
      case ReportKind.deliveries:
        title = 'Delivery report'; columns = ['Order ID','Customer','Delivery date','Status'];
        final list = allOrders.where((o) => bounds.contains(o.deliveryDate)).toList();
        summary = '${list.length} scheduled deliveries';
        for (final o in list) { rows.add(ReportRow(o.id, '${o.deliveryDate.day}/${o.deliveryDate.month}/${o.deliveryDate.year}', subtitle: '${OrderStore.instance.customerName(o.customerId)} • ${o.status}')); csv.add([o.id, OrderStore.instance.customerName(o.customerId), o.deliveryDate.toIso8601String(), o.status]); }
        break;
      case ReportKind.customers:
        title = 'Customer report'; columns = ['Customer ID','Name','Phone','Created','Order count'];
        final repeat = customers.where((c) => OrderStore.instance.forCustomer(c.id).length > 1).length;
        summary = '${customers.length} new • $repeat repeat';
        for (final c in customers) { final count = OrderStore.instance.forCustomer(c.id).length; rows.add(ReportRow(c.name, count.toString(), subtitle: '${c.phone} • ${c.id}')); csv.add([c.id, c.name, c.phone, c.createdAt.toIso8601String(), count.toString()]); }
        break;
      case ReportKind.expenses:
        title = 'Expense report'; columns = ['Category','Total amount'];
        final total = expenses.fold<double>(0, (s, e) => s + e.amount);
        summary = _money(total);
        final byCategory = <String, double>{};
        for (final e in expenses) { byCategory.update(e.category, (value) => value + e.amount, ifAbsent: () => e.amount); }
        for (final entry in byCategory.entries) { rows.add(ReportRow(entry.key, _money(entry.value), subtitle: 'Total recorded expenses in this category')); csv.add([entry.key, entry.value.toStringAsFixed(2)]); }
        break;
      case ReportKind.profitLoss:
        title = 'Profit & loss report'; columns = ['Metric','Amount'];
        final income = orders.fold<double>(0, (s, o) => s + o.total);
        final cost = expenses.fold<double>(0, (s, e) => s + e.amount);
        final net = income - cost;
        summary = _money(net);
        rows.add(ReportRow('Order value', _money(income)));
        rows.add(ReportRow('Recorded expenses', _money(cost)));
        rows.add(ReportRow('Net (order value − expenses)', _money(net)));
        csv.add(['Order value', income.toStringAsFixed(2)]); csv.add(['Recorded expenses', cost.toStringAsFixed(2)]); csv.add(['Net', net.toStringAsFixed(2)]);
        break;
      case ReportKind.inventory:
        title = 'Inventory report'; columns = ['Item','Category','Quantity','Unit','Unit cost','Stock value','Stock status'];
        final items = InventoryStore.instance.items;
        summary = _money(InventoryStore.instance.stockValue);
        for (final i in items) { rows.add(ReportRow(i.name, '${i.quantity} ${i.unit}', subtitle: '${i.category} • Value ${_money(i.stockValue)}${i.isLowStock ? ' • LOW STOCK' : ''}')); csv.add([i.name, i.category, i.quantity.toString(), i.unit, i.unitCost.toStringAsFixed(2), i.stockValue.toStringAsFixed(2), i.isLowStock ? 'Low stock' : 'OK']); }
        break;
      case ReportKind.staff:
        title = 'Staff report'; columns = ['Name','Role','Phone','Status','Attendance days'];
        final members = StaffStore.instance.members;
        summary = '${members.length} staff members';
        for (final s in members) { rows.add(ReportRow(s.name, s.isActive ? 'Active' : 'Inactive', subtitle: '${s.role} • ${s.presentDays} attendance days')); csv.add([s.name, s.role, s.phone, s.isActive ? 'Active' : 'Inactive', s.presentDays.toString()]); }
        break;
    }
    return ReportData(title: title, summary: summary, rows: rows, columns: columns, csvRows: csv);
  }
}
