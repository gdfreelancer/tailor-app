import 'package:flutter/material.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../widgets/setup_scaffold.dart';

class BusinessPreferencesScreen extends StatefulWidget {
  const BusinessPreferencesScreen({super.key, this.isEditing = false});
  final bool isEditing;
  @override
  State<BusinessPreferencesScreen> createState() => _BusinessPreferencesScreenState();
}

class _BusinessPreferencesScreenState extends State<BusinessPreferencesScreen> {
  final _prefix = TextEditingController(text: 'ORD');
  final _advance = TextEditingController(text: '30');
  bool _deliveryReminder = true;
  bool _paymentReminder = true;
  final Set<String> _days = {'Mon','Tue','Wed','Thu','Fri','Sat'};
  @override void initState() { super.initState(); _loadSaved(); }
  Future<void> _loadSaved() async { final values = await PreferencesService().readAll(); if (!mounted) return; _prefix.text = values['orderPrefix'] ?? 'ORD'; _advance.text = (values['defaultAdvancePercent'] ?? 30).toString(); _deliveryReminder = values['deliveryReminder'] ?? true; _paymentReminder = values['paymentReminder'] ?? true; _days..clear()..addAll(List<String>.from(values['workingDays'] ?? ['Mon','Tue','Wed','Thu','Fri','Sat'])); setState(() {}); }

  @override
  void dispose() { _prefix.dispose(); _advance.dispose(); super.dispose(); }

  Future<void> _finish() async {
    FocusScope.of(context).unfocus();
    final percentage = int.tryParse(_advance.text) ?? 30;
    if (percentage < 0 || percentage > 100 || _prefix.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter a valid order prefix and advance percentage (0–100).')));
      return;
    }
    final prefs = PreferencesService();
    await prefs.saveAll({
      'orderPrefix': _prefix.text.trim().toUpperCase(),
      'defaultAdvancePercent': percentage,
      'deliveryReminder': _deliveryReminder,
      'paymentReminder': _paymentReminder,
      'workingDays': _days.toList(),
    });
    if (!widget.isEditing) await prefs.completeSetup();
    if (!mounted) return;
    if (widget.isEditing) { Navigator.pop(context); } else { Navigator.of(context).popUntil((route) => route.isFirst); }
  }

  @override
  Widget build(BuildContext context) => SetupScaffold(
        step: 5,
        title: 'Business preferences',
        subtitle: 'Set defaults for order numbers, advances, reminders and working days.',
        bottom: AppButton(label: widget.isEditing ? 'Save preferences' : 'Finish setup', onPressed: _finish),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Order number prefix', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 8),
          TextField(controller: _prefix, textCapitalization: TextCapitalization.characters, decoration: const InputDecoration(hintText: 'ORD')),
          const SizedBox(height: 20),
          const Text('Default advance payment', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 8),
          TextField(controller: _advance, keyboardType: TextInputType.number, decoration: const InputDecoration(suffixText: '%', hintText: '30')),
          const SizedBox(height: 20),
          const Text('Local reminders', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, activeColor: AppColors.olive, title: const Text('Delivery reminders', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)), subtitle: const Text('Remind me about upcoming deliveries', style: TextStyle(fontSize: 11, color: AppColors.muted)), value: _deliveryReminder, onChanged: (v) => setState(() => _deliveryReminder = v)),
          SwitchListTile.adaptive(contentPadding: EdgeInsets.zero, activeColor: AppColors.olive, title: const Text('Payment reminders', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700)), subtitle: const Text('Keep pending collections visible', style: TextStyle(fontSize: 11, color: AppColors.muted)), value: _paymentReminder, onChanged: (v) => setState(() => _paymentReminder = v)),
          const SizedBox(height: 12),
          const Text('Working days', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'].map((day) {
            final selected = _days.contains(day);
            return FilterChip(
              label: Text(day),
              selected: selected,
              showCheckmark: false,
              selectedColor: AppColors.sand,
              side: BorderSide(color: selected ? AppColors.brown : AppColors.border),
              onSelected: (v) => setState(() { if (v) { _days.add(day); } else { _days.remove(day); } }),
            );
          }).toList()),
          const SizedBox(height: 12),
          Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .4), borderRadius: BorderRadius.circular(16)), child: const Text('Your preferences are stored securely on this device. Customer, order and payment records are not stored in this phase.', style: TextStyle(fontSize: 11, height: 1.5, color: AppColors.deepBrown))),
        ]),
      );
}
