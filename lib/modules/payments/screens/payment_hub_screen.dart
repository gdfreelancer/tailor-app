import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import 'payment_dashboard_screen.dart';
import 'payment_history_screen.dart';
import '../../expenses/screens/expense_dashboard_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../inventory/screens/inventory_dashboard_screen.dart';
import '../../staff/screens/staff_dashboard_screen.dart';
import '../../reports/screens/reports_dashboard_screen.dart';
import '../../reminders/screens/reminders_screen.dart';

class PaymentHubScreen extends StatelessWidget {
  const PaymentHubScreen({super.key, this.onOpenSettings});
  final Future<void> Function()? onOpenSettings;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Shop finances')),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      _tile(context, 'Payments & collections', 'Collect payments, refunds and track balances', FontAwesomeIcons.wallet, const PaymentDashboardScreen()),
      _tile(context, 'Expenses', 'Record and review shop expenses', FontAwesomeIcons.receipt, const ExpenseDashboardScreen()),
      _tile(context, 'Inventory', 'Manage fabric, materials and stock levels', FontAwesomeIcons.boxesStacked, const InventoryDashboardScreen()),
      _tile(context, 'Staff', 'Manage team members and attendance', FontAwesomeIcons.userGroup, const StaffDashboardScreen()),
      _tile(context, 'Transaction history', 'View every payment and refund', FontAwesomeIcons.clockRotateLeft, const PaymentHistoryScreen()),
      _tile(context, 'Reports & documents', 'Business analytics, invoices and exports', FontAwesomeIcons.chartPie, const ReportsDashboardScreen()),
      _tile(context, 'Reminders', 'Delivery, payment and personal reminders', FontAwesomeIcons.bell, const RemindersScreen()),
      _tile(context, 'Settings', 'Shop preferences and app settings', FontAwesomeIcons.gear, const SettingsScreen(), onTap: onOpenSettings == null ? null : () => onOpenSettings!()),
    ]),
  );
  Widget _tile(BuildContext context, String title, String subtitle, FaIconData icon, Widget page, {VoidCallback? onTap}) => Padding(
    padding: const EdgeInsets.only(bottom: 11),
    child: ListTile(
      contentPadding: const EdgeInsets.all(13),
      tileColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.border)),
      leading: CircleAvatar(backgroundColor: AppColors.background, child: FaIcon(icon, size: 15, color: AppColors.brown)),
      title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 10)),
      trailing: const FaIcon(FontAwesomeIcons.chevronRight, size: 12),
      onTap: onTap ?? () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
    ),
  );
}
