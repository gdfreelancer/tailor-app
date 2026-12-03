import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../models/customer.dart';
import '../services/customer_store.dart';
import 'customer_form_screen.dart';
import 'customer_details_screen.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});
  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  final _search = TextEditingController();
  String _filter = 'All';

  @override
  void dispose() { _search.dispose(); super.dispose(); }

  List<Customer> get _filtered {
    final query = _search.text.trim().toLowerCase();
    return CustomerStore.instance.customers.where((customer) {
      final matches = customer.name.toLowerCase().contains(query) || customer.phone.contains(query) || customer.id.toLowerCase().contains(query);
      final recent = DateTime.now().difference(customer.createdAt).inDays <= 30;
      return matches && (_filter == 'All' || (_filter == 'Recent' && recent) || (_filter == 'With measurements' && customer.measurements.isNotEmpty));
    }).toList();
  }

  Future<void> _add() async {
    final created = await Navigator.push<bool>(context, MaterialPageRoute(builder: (_) => const CustomerFormScreen()));
    if (created == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Customers', style: TextStyle(fontWeight: FontWeight.w900)), actions: [
      Padding(padding: const EdgeInsets.only(right: 16), child: Center(child: Text('${CustomerStore.instance.customers.length} total', style: const TextStyle(color: AppColors.muted, fontSize: 11)))),
    ]),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: _add,
      backgroundColor: AppColors.brown,
      foregroundColor: Colors.white,
      icon: const FaIcon(FontAwesomeIcons.userPlus, size: 15),
      label: const Text('Add customer', style: TextStyle(fontWeight: FontWeight.w700)),
    ),
    body: Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
        child: TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Search name, phone or customer ID',
            prefixIcon: const FaIcon(FontAwesomeIcons.magnifyingGlass, size: 15, color: AppColors.muted),
            suffixIcon: _search.text.isEmpty ? null : IconButton(icon: const FaIcon(FontAwesomeIcons.xmark, size: 14), onPressed: () { _search.clear(); setState(() {}); }),
          ),
        ),
      ),
      SizedBox(height: 42, child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        children: ['All','Recent','With measurements'].map((filter) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(filter),
            selected: _filter == filter,
            onSelected: (_) => setState(() => _filter = filter),
            selectedColor: AppColors.sand,
            side: BorderSide(color: _filter == filter ? AppColors.brown : AppColors.border),
            labelStyle: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _filter == filter ? AppColors.deepBrown : AppColors.muted),
          ),
        )).toList(),
      )),
      const SizedBox(height: 12),
      Expanded(child: _filtered.isEmpty
        ? _EmptyCustomers(onAdd: _add, hasSearch: _search.text.isNotEmpty)
        : ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
            itemCount: _filtered.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final customer = _filtered[index];
              return Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => CustomerDetailsScreen(customerId: customer.id)));
                    if (mounted) setState(() {});
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(children: [
                      Container(width: 48, height: 48, alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .55), borderRadius: BorderRadius.circular(16)), child: Text(customer.name.trim().isEmpty ? '?' : customer.name.trim()[0].toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.brown))),
                      const SizedBox(width: 13),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(customer.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
                        const SizedBox(height: 4),
                        Text(customer.phone, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                        const SizedBox(height: 6),
                        Text('${customer.id}  •  ${customer.measurements.length} measurement profiles', style: const TextStyle(fontSize: 9, color: AppColors.muted)),
                      ])),
                      const FaIcon(FontAwesomeIcons.chevronRight, size: 12, color: AppColors.taupe),
                    ]),
                  ),
                ),
              );
            },
          )),
    ]),
  );
}

class _EmptyCustomers extends StatelessWidget {
  const _EmptyCustomers({required this.onAdd, required this.hasSearch});
  final VoidCallback onAdd;
  final bool hasSearch;
  @override
  Widget build(BuildContext context) => Center(child: Padding(
    padding: const EdgeInsets.all(32),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 76, height: 76, decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .45), shape: BoxShape.circle), child: const FaIcon(FontAwesomeIcons.users, size: 28, color: AppColors.brown)),
      const SizedBox(height: 17),
      Text(hasSearch ? 'No matching customers' : 'No customers yet', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
      const SizedBox(height: 7),
      Text(hasSearch ? 'Try another name, phone number or ID.' : 'Add your first customer to start saving garment measurements.', textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5)),
      if (!hasSearch) ...[const SizedBox(height: 18), SizedBox(width: 190, child: AppButton(label: 'Add customer', onPressed: onAdd))],
    ]),
  ));
}
