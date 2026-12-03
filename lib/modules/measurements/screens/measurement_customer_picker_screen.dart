import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../customers/models/customer.dart';
import '../../customers/services/customer_store.dart';
import '../../customers/screens/customer_form_screen.dart';
import 'measurement_list_screen.dart';

class MeasurementCustomerPickerScreen extends StatefulWidget {
  const MeasurementCustomerPickerScreen({super.key});

  @override
  State<MeasurementCustomerPickerScreen> createState() => _MeasurementCustomerPickerScreenState();
}

class _MeasurementCustomerPickerScreenState extends State<MeasurementCustomerPickerScreen> {
  Future<void> _addCustomer() async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => const CustomerFormScreen()));
    if (mounted) setState(() {});
  }

  Future<void> _openMeasurements(Customer customer) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => MeasurementListScreen(customerId: customer.id)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final customers = CustomerStore.instance.customers;
    return Scaffold(
      appBar: AppBar(title: const Text('Choose customer', style: TextStyle(fontWeight: FontWeight.w900))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCustomer,
        backgroundColor: AppColors.brown,
        foregroundColor: Colors.white,
        icon: const FaIcon(FontAwesomeIcons.userPlus, size: 14),
        label: const Text('Add customer'),
      ),
      body: customers.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const FaIcon(FontAwesomeIcons.users, size: 34, color: AppColors.taupe),
                    const SizedBox(height: 14),
                    const Text('Add a customer first', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
                    const SizedBox(height: 7),
                    const Text('Measurement profiles are organized under each customer.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5)),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(onPressed: _addCustomer, icon: const FaIcon(FontAwesomeIcons.plus, size: 13), label: const Text('Add customer')),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 100),
              itemCount: customers.length,
              separatorBuilder: (_, __) => const SizedBox(height: 9),
              itemBuilder: (context, index) {
                final customer = customers[index];
                return ListTile(
                  tileColor: AppColors.surface,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.border)),
                  leading: CircleAvatar(backgroundColor: AppColors.sand, child: const FaIcon(FontAwesomeIcons.user, size: 15, color: AppColors.brown)),
                  title: Text(customer.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
                  subtitle: Text('${customer.phone} • ${customer.measurements.length} profiles', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                  trailing: const FaIcon(FontAwesomeIcons.chevronRight, size: 12, color: AppColors.taupe),
                  onTap: () => _openMeasurements(customer),
                );
              },
            ),
    );
  }
}
