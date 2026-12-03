import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/section_heading.dart';
import '../../customers/screens/customer_list_screen.dart';
import '../../customers/services/customer_store.dart';
import '../../measurements/screens/measurement_customer_picker_screen.dart';
import '../../orders/services/order_store.dart';
import '../../orders/screens/order_list_screen.dart';
import '../../orders/screens/order_form_screen.dart';
import '../../calendar/screens/calendar_screen.dart';
import '../../payments/services/payment_store.dart';
import '../../expenses/services/expense_store.dart';
import '../../payments/screens/payment_hub_screen.dart';
import '../../payments/screens/payment_dashboard_screen.dart';
import '../../expenses/screens/expense_dashboard_screen.dart';
import '../../inventory/services/inventory_store.dart';
import '../../staff/services/staff_store.dart';
import '../../inventory/screens/inventory_dashboard_screen.dart';
import '../../staff/screens/staff_dashboard_screen.dart';
import '../../reports/screens/reports_dashboard_screen.dart';
import '../../reminders/screens/reminders_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.onOpenSettings});
  final Future<void> Function() onOpenSettings;
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedTab = 0;
  String _shopName = 'Your tailoring studio';
  String _ownerName = 'Welcome back';

  @override
  void initState() { super.initState(); _loadShop(); }
  Future<void> _loadShop() async {
    final prefs = PreferencesService();
    final shop = await prefs.read<String>('shopName');
    final owner = await prefs.read<String>('ownerName');
    if (!mounted) return;
    setState(() { _shopName = shop ?? _shopName; _ownerName = owner ?? _ownerName; });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        bottomNavigationBar: _buildBottomNavigation(),
      body: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 110),
                sliver: SliverList(delegate: SliverChildListDelegate([
                  Row(children: [
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(_ownerName, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                      const SizedBox(height: 3),
                      Text(_shopName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                    ])),
                    InkWell(
                      onTap: _openSettingsAndRefresh,
                      borderRadius: BorderRadius.circular(16),
                      child: Container(width: 46, height: 46, decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)), child: const FaIcon(FontAwesomeIcons.gear, size: 18, color: AppColors.deepBrown)),
                    ),
                  ]),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.deepBrown, AppColors.brown], begin: Alignment.topLeft, end: Alignment.bottomRight),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Text('YOUR WORKSPACE', style: TextStyle(color: Color(0xFFE8D8C7), fontSize: 10, letterSpacing: 1.6, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 12),
                      const Text('A better day starts\nwith a perfect stitch.', style: TextStyle(color: Colors.white, fontSize: 22, height: 1.25, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 18),
                      Row(children: [
                        const FaIcon(FontAwesomeIcons.scissors, size: 17, color: Color(0xFFEAD6C2)),
                        const SizedBox(width: 9),
                        const Text('Your tailoring journey starts here', style: TextStyle(color: Color(0xFFF3E7DC), fontSize: 11)),
                      ]),
                    ]),
                  ),
                  const SizedBox(height: 25),
                  const SectionHeading(title: 'Shop overview', subtitle: 'Your activity cards will appear here as you add records.'),
                  const SizedBox(height: 13),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 11,
                    crossAxisSpacing: 11,
                    childAspectRatio: 1.55,
                    children: [
                      _OverviewCard(icon: FontAwesomeIcons.clipboardList, label: 'Total orders', value: OrderStore.instance.orders.length.toString(), tone: AppColors.brown),
                      _OverviewCard(icon: FontAwesomeIcons.userGroup, label: 'Customers', value: CustomerStore.instance.customers.length.toString(), tone: AppColors.olive),
                      _OverviewCard(icon: FontAwesomeIcons.wallet, label: 'Collected', value: '₹${PaymentStore.instance.totalCollected.toStringAsFixed(0)}', tone: AppColors.mutedBrown),
                      _OverviewCard(icon: FontAwesomeIcons.clock, label: 'Due payments', value: '₹${PaymentStore.instance.outstanding.toStringAsFixed(0)}', tone: AppColors.deepBrown),
                      _OverviewCard(icon: FontAwesomeIcons.receipt, label: 'Expenses', value: '₹${ExpenseStore.instance.total.toStringAsFixed(0)}', tone: AppColors.danger),
                      _OverviewCard(icon: FontAwesomeIcons.boxesStacked, label: 'Stock items', value: InventoryStore.instance.items.length.toString(), tone: AppColors.olive),
                      _OverviewCard(icon: FontAwesomeIcons.userGroup, label: 'Active staff', value: StaffStore.instance.activeMembers.length.toString(), tone: AppColors.brown),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const SectionHeading(title: 'Quick actions', subtitle: 'Get to your daily shop tasks quickly.'),
                  const SizedBox(height: 13),
                  Wrap(spacing: 10, runSpacing: 10, children: [
                    _QuickAction(icon: FontAwesomeIcons.userPlus, title: 'Customers', onTap: _openCustomers),
                    _QuickAction(icon: FontAwesomeIcons.rulerCombined, title: 'Measurements', onTap: _openMeasurements),
                    _QuickAction(icon: FontAwesomeIcons.scissors, title: 'New order', onTap: _createOrder),
                    _QuickAction(icon: FontAwesomeIcons.calendarDays, title: 'Calendar', onTap: _openCalendar),
                    _QuickAction(icon: FontAwesomeIcons.wallet, title: 'Payments', onTap: _openPayments),
                    _QuickAction(icon: FontAwesomeIcons.receipt, title: 'Expenses', onTap: _openExpenses),
                    _QuickAction(icon: FontAwesomeIcons.boxesStacked, title: 'Inventory', onTap: _openInventory),
                    _QuickAction(icon: FontAwesomeIcons.userGroup, title: 'Staff', onTap: _openStaff),
                    _QuickAction(icon: FontAwesomeIcons.chartPie, title: 'Reports', onTap: _openReports),
                    _QuickAction(icon: FontAwesomeIcons.bell, title: 'Reminders', onTap: _openReminders),
                  ]),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.border)),
                    child: const Row(children: [
                      FaIcon(FontAwesomeIcons.cloudArrowDown, color: AppColors.olive, size: 20),
                      SizedBox(width: 12),
                      Expanded(child: Text('Offline-first workspace', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800))),
                      Text('READY', style: TextStyle(color: AppColors.olive, fontSize: 9, fontWeight: FontWeight.w900, letterSpacing: 1)),
                    ]),
                  ),
                ])),
              ),
            ],
          ),
        ),
      );
  Future<void> _openSettingsAndRefresh() async {
    await widget.onOpenSettings();
    if (mounted) await _loadShop();
  }

  void _openMeasurements() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const MeasurementCustomerPickerScreen()));
    if (mounted) setState(() {});
  }

  void _openOrders() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderListScreen()));
    if (mounted) setState(() {});
  }

  void _createOrder() async {
    if (CustomerStore.instance.customers.isEmpty) {
      _openCustomers();
      return;
    }
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const OrderFormScreen()));
    if (mounted) setState(() {});
  }

  void _openCalendar() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const CalendarScreen()));
    if (mounted) setState(() {});
  }

  void _openInventory() async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const InventoryDashboardScreen())); if (mounted) setState(() {}); }
  void _openStaff() async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const StaffDashboardScreen())); if (mounted) setState(() {}); }

  void _openReminders() async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const RemindersScreen())); if (mounted) setState(() {}); }

  void _openReports() async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportsDashboardScreen())); if (mounted) setState(() {}); }

  void _openPayments() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const PaymentDashboardScreen()));
    if (mounted) setState(() {});
  }

  void _openExpenses() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const ExpenseDashboardScreen()));
    if (mounted) setState(() {});
  }

  void _openFinances() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => PaymentHubScreen(onOpenSettings: _openSettingsAndRefresh)));
    if (mounted) setState(() {});
  }

  void _openCustomers() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerListScreen()));
    if (mounted) setState(() {});
  }

  Widget _buildBottomNavigation() {
    const items = [
      (FontAwesomeIcons.house, 'Home'),
      (FontAwesomeIcons.users, 'Customers'),
      (FontAwesomeIcons.scissors, 'Orders'),
      (FontAwesomeIcons.calendarDays, 'Calendar'),
      (FontAwesomeIcons.bars, 'More'),
    ];
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 10, 8, 18),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: List.generate(items.length, (index) {
          final selected = _selectedTab == index;
          return InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () {
              setState(() => _selectedTab = index);
              if (index == 1) {
                _openCustomers();
              } else if (index == 2) {
                _openOrders();
              } else if (index == 3) {
                _openCalendar();
              } else if (index == 4) {
                _openFinances();
              } else if (index != 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${items[index].$2} will be available in an upcoming phase.')),
                );
                setState(() => _selectedTab = 0);
              }
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
              decoration: BoxDecoration(
                color: selected ? AppColors.sand.withValues(alpha: .55) : Colors.transparent,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FaIcon(items[index].$1, size: 17, color: selected ? AppColors.brown : AppColors.muted),
                  const SizedBox(height: 4),
                  Text(items[index].$2, style: TextStyle(fontSize: 9, fontWeight: selected ? FontWeight.w800 : FontWeight.w600, color: selected ? AppColors.brown : AppColors.muted)),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

}

class _OverviewCard extends StatelessWidget {
  const _OverviewCard({required this.icon, required this.label, required this.value, required this.tone});
  final FaIconData icon; final String label; final String value; final Color tone;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(19), border: Border.all(color: AppColors.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          FaIcon(icon, color: tone, size: 17),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            Text(label, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
          ]),
        ]),
      );
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.title, this.onTap});
  final FaIconData icon; final String title; final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
        width: 150,
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 14),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.border)),
        child: Row(children: [
          FaIcon(icon, size: 15, color: AppColors.brown),
          const SizedBox(width: 9),
          Expanded(child: Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700))),
        ]),
      ));
}
