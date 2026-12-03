import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../customers/services/customer_store.dart';
import '../models/measurement_profile.dart';
import 'measurement_form_screen.dart';

class MeasurementDetailsScreen extends StatefulWidget {
  const MeasurementDetailsScreen({super.key, required this.customerId, required this.profileId});
  final String customerId;
  final String profileId;
  @override
  State<MeasurementDetailsScreen> createState() => _MeasurementDetailsScreenState();
}

class _MeasurementDetailsScreenState extends State<MeasurementDetailsScreen> {
  MeasurementProfile? get _profile {
    final customer = CustomerStore.instance.find(widget.customerId);
    for (final profile in customer?.measurements ?? <MeasurementProfile>[]) {
      if (profile.id == widget.profileId) return profile;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final profile = _profile;
    if (profile == null) return const Scaffold(body: Center(child: Text('Measurement profile not found')));
    final customer = CustomerStore.instance.find(widget.customerId)!;
    return Scaffold(
      appBar: AppBar(title: const Text('Measurement details', style: TextStyle(fontWeight: FontWeight.w900)), actions: [
        IconButton(onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => MeasurementFormScreen(customerId: customer.id, profile: profile)));
          if (mounted) setState(() {});
        }, icon: const FaIcon(FontAwesomeIcons.penToSquare, size: 16, color: AppColors.brown)),
        IconButton(onPressed: () async {
          final confirm = await showModalBottomSheet<bool>(
            context: context,
            backgroundColor: AppColors.surface,
            builder: (context) => Padding(
              padding: const EdgeInsets.fromLTRB(22, 25, 22, 28),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Delete measurements?', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                const Text('This removes this profile from the current session.', style: TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 18),
                Row(children: [
                  Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel'))),
                  const SizedBox(width: 10),
                  Expanded(child: ElevatedButton(style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger), onPressed: () => Navigator.pop(context, true), child: const Text('Delete'))),
                ]),
              ]),
            ),
          );
          if (confirm == true && mounted) {
            CustomerStore.instance.deleteMeasurement(customer, profile);
            Navigator.pop(context, true);
          }
        }, icon: const FaIcon(FontAwesomeIcons.trashCan, size: 15, color: AppColors.danger)),
      ]),
      body: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 30), children: [
        Container(padding: const EdgeInsets.all(18), decoration: BoxDecoration(color: AppColors.deepBrown, borderRadius: BorderRadius.circular(20)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(profile.garment.toUpperCase(), style: const TextStyle(color: Color(0xFFE9D8C7), fontSize: 10, letterSpacing: 1.5, fontWeight: FontWeight.w900)),
          const SizedBox(height: 7),
          Text(customer.name, style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text('${profile.values.length} measurement points  •  ${profile.unit}', style: const TextStyle(color: Color(0xFFF0E3D7), fontSize: 11)),
        ])),
        const SizedBox(height: 18),
        ...profile.values.entries.map((entry) => Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
          child: Row(children: [
            Expanded(child: Text(entry.key, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))),
            Text('${entry.value.toStringAsFixed(1)} ${profile.unit}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.brown)),
          ]),
        )),
        if (profile.notes.isNotEmpty) ...[
          const SizedBox(height: 10),
          Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .4), borderRadius: BorderRadius.circular(15)), child: Text('Notes: ${profile.notes}', style: const TextStyle(fontSize: 12, height: 1.5, color: AppColors.deepBrown))),
        ],
      ]),
    );
  }
}
