import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../customers/services/customer_store.dart';
import '../models/measurement_profile.dart';
import 'measurement_form_screen.dart';
import 'measurement_details_screen.dart';
import 'measurement_compare_screen.dart';

class MeasurementListScreen extends StatefulWidget {
  const MeasurementListScreen({super.key, required this.customerId});
  final String customerId;
  @override
  State<MeasurementListScreen> createState() => _MeasurementListScreenState();
}

class _MeasurementListScreenState extends State<MeasurementListScreen> {
  String _filter = 'All';
  @override
  Widget build(BuildContext context) {
    final customer = CustomerStore.instance.find(widget.customerId);
    if (customer == null) return const Scaffold(body: Center(child: Text('Customer not found')));
    final profiles = customer.measurements.where((p) => _filter == 'All' || p.garment == _filter).toList();
    final garments = ['All', ...customer.measurements.map((p) => p.garment).toSet()];
    return Scaffold(
      appBar: AppBar(title: const Text('Measurement history', style: TextStyle(fontWeight: FontWeight.w900))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => MeasurementFormScreen(customerId: customer.id)));
          if (mounted) setState(() {});
        },
        backgroundColor: AppColors.brown, foregroundColor: Colors.white,
        icon: const FaIcon(FontAwesomeIcons.plus, size: 14), label: const Text('Add profile'),
      ),
      body: Column(children: [
        Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: Row(children: [
          Expanded(child: Text(customer.name, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.muted, fontSize: 12))),
          if (customer.measurements.length >= 2) TextButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MeasurementCompareScreen(first: customer.measurements[1], second: customer.measurements[0]))),
            icon: const FaIcon(FontAwesomeIcons.codeCompare, size: 12),
            label: const Text('Compare latest', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800)),
            style: TextButton.styleFrom(foregroundColor: AppColors.brown),
          ),
        ])),
        SizedBox(height: 40, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 20), children: garments.map((g) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(label: Text(g), selected: _filter == g, onSelected: (_) => setState(() => _filter = g), selectedColor: AppColors.sand, side: BorderSide(color: _filter == g ? AppColors.brown : AppColors.border)),
        )).toList())),
        const SizedBox(height: 12),
        Expanded(child: profiles.isEmpty
          ? const Center(child: Text('No measurements in this category yet.', style: TextStyle(color: AppColors.muted, fontSize: 12)))
          : ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
            itemCount: profiles.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final profile = profiles[index];
              return Material(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(18),
                child: InkWell(
                  borderRadius: BorderRadius.circular(18),
                  onTap: () async {
                    await Navigator.push(context, MaterialPageRoute(builder: (_) => MeasurementDetailsScreen(customerId: customer.id, profileId: profile.id)));
                    if (mounted) setState(() {});
                  },
                  child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
                    Container(width: 46, height: 46, decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .5), borderRadius: BorderRadius.circular(14)), child: const FaIcon(FontAwesomeIcons.rulerCombined, color: AppColors.brown, size: 17)),
                    const SizedBox(width: 13),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(profile.garment, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                      const SizedBox(height: 4),
                      Text('${profile.values.length} values  •  ${profile.unit}  •  ${_date(profile.createdAt)}', style: const TextStyle(fontSize: 10, color: AppColors.muted)),
                    ])),
                    const FaIcon(FontAwesomeIcons.chevronRight, size: 12, color: AppColors.taupe),
                  ])),
                ),
              );
            },
          )),
      ]),
    );
  }

  String _date(DateTime date) => '${date.day.toString().padLeft(2,'0')}/${date.month.toString().padLeft(2,'0')}/${date.year}';
}
