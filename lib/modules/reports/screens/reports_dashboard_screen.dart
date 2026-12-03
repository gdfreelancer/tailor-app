import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/section_heading.dart';
import '../models/report_filter.dart';
import '../services/report_service.dart';
import 'report_detail_screen.dart';
import '../../documents/screens/document_center_screen.dart';

class ReportsDashboardScreen extends StatefulWidget {
  const ReportsDashboardScreen({super.key});
  @override
  State<ReportsDashboardScreen> createState() => _ReportsDashboardScreenState();
}
class _ReportsDashboardScreenState extends State<ReportsDashboardScreen> {
  ReportPeriod _period = ReportPeriod.thisMonth;
  DateTime? _start, _end;
  ReportFilter get _filter => ReportFilter(period: _period, start: _start, end: _end);
  final _items = const [
    (ReportKind.sales, 'Sales report', 'Order value over time', FontAwesomeIcons.chartLine),
    (ReportKind.collections, 'Collection report', 'Payments and refunds', FontAwesomeIcons.wallet),
    (ReportKind.pending, 'Pending balances', 'Customer dues by order', FontAwesomeIcons.hourglassHalf),
    (ReportKind.orders, 'Order report', 'Orders grouped by status', FontAwesomeIcons.scissors),
    (ReportKind.deliveries, 'Delivery report', 'Scheduled delivery dates', FontAwesomeIcons.calendarCheck),
    (ReportKind.customers, 'Customer report', 'New and repeat customers', FontAwesomeIcons.users),
    (ReportKind.expenses, 'Expense report', 'Expenses by date and category', FontAwesomeIcons.receipt),
    (ReportKind.profitLoss, 'Profit & loss', 'Order value less recorded expenses', FontAwesomeIcons.scaleBalanced),
    (ReportKind.inventory, 'Inventory report', 'Stock quantities and value', FontAwesomeIcons.boxesStacked),
    (ReportKind.staff, 'Staff report', 'Team and attendance overview', FontAwesomeIcons.userGroup),
  ];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Reports & documents')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: AppColors.deepBrown, borderRadius: BorderRadius.circular(20)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('BUSINESS INSIGHTS', style: TextStyle(color: AppColors.sand, fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w800)),
        SizedBox(height: 8), Text('Understand your shop\nat a glance.', style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w900, height: 1.2)),
        SizedBox(height: 6), Text('Reports use the records currently available in this session.', style: TextStyle(color: Color(0xFFE9DED2), fontSize: 11)),
      ])),
      const SizedBox(height: 22),
      const SectionHeading(title: 'Report period', subtitle: 'Choose the time range for date-based reports.'),
      const SizedBox(height: 12),
      Wrap(spacing: 7, runSpacing: 8, children: ReportPeriod.values.map((p) => ChoiceChip(label: Text(_label(p)), selected: _period == p, onSelected: (_) => _selectPeriod(p))).toList()),
      if (_period == ReportPeriod.custom) ...[
        const SizedBox(height: 10),
        Row(children: [Expanded(child: OutlinedButton(onPressed: _pickStart, child: Text(_start == null ? 'Start date' : _date(_start!)))), const SizedBox(width: 8), Expanded(child: OutlinedButton(onPressed: _pickEnd, child: Text(_end == null ? 'End date' : _date(_end!))))]),
      ],
      const SizedBox(height: 22),
      const SectionHeading(title: 'Reports', subtitle: 'Open a report to review details and export CSV.'),
      const SizedBox(height: 10),
      ..._items.map((item) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Material(color: AppColors.surface, borderRadius: BorderRadius.circular(16), child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.border)),
        leading: CircleAvatar(backgroundColor: AppColors.background, child: FaIcon(item.$4, color: AppColors.brown, size: 16)),
        title: Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        subtitle: Text(item.$3, style: const TextStyle(fontSize: 10)),
        trailing: const FaIcon(FontAwesomeIcons.chevronRight, size: 12),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ReportDetailScreen(kind: item.$1, filter: _filter))),
      )))),
      const SizedBox(height: 14),
      Material(color: AppColors.sand.withValues(alpha: .35), borderRadius: BorderRadius.circular(18), child: ListTile(
        leading: const CircleAvatar(backgroundColor: AppColors.surface, child: FaIcon(FontAwesomeIcons.fileInvoice, color: AppColors.brown, size: 17)),
        title: const Text('Document center', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
        subtitle: const Text('Invoices, receipts, measurement and work sheets', style: TextStyle(fontSize: 10)),
        trailing: const FaIcon(FontAwesomeIcons.chevronRight, size: 12),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DocumentCenterScreen())),
      )),
    ]),
  );
  String _label(ReportPeriod p) => switch (p) { ReportPeriod.today => 'Today', ReportPeriod.yesterday => 'Yesterday', ReportPeriod.thisWeek => 'This week', ReportPeriod.thisMonth => 'This month', ReportPeriod.lastMonth => 'Last month', ReportPeriod.thisYear => 'This year', ReportPeriod.custom => 'Custom' };
  String _date(DateTime d) => '${d.day.toString().padLeft(2,'0')}/${d.month.toString().padLeft(2,'0')}/${d.year}';
  void _selectPeriod(ReportPeriod p) async {
    if (p == ReportPeriod.custom) { setState(() { _period = p; _start ??= DateTime.now(); _end ??= DateTime.now(); }); return; }
    setState(() => _period = p);
  }
  Future<void> _pickStart() async { final d = await showDatePicker(context: context, initialDate: _start ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100)); if (d != null) setState(() => _start = d); }
  Future<void> _pickEnd() async { final d = await showDatePicker(context: context, initialDate: _end ?? _start ?? DateTime.now(), firstDate: DateTime(2000), lastDate: DateTime(2100)); if (d != null) setState(() => _end = d); }
}
