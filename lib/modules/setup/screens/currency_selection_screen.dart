import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../widgets/setup_scaffold.dart';
import 'measurement_unit_screen.dart';

class CurrencySelectionScreen extends StatefulWidget {
  const CurrencySelectionScreen({super.key});
  @override
  State<CurrencySelectionScreen> createState() => _CurrencySelectionScreenState();
}

class _CurrencySelectionScreenState extends State<CurrencySelectionScreen> {
  String _selected = 'INR';
  @override void initState() { super.initState(); _loadSelection(); }
  Future<void> _loadSelection() async { final value = await PreferencesService().read<String>('currency'); if (mounted && value != null) setState(() => _selected = value); }
  final _currencies = const [('INR','₹','Indian Rupee'),('USD','\,('AED','د.إ','UAE Dirham'),('GBP','£','British Pound'),('EUR','€','Euro')];

  Future<void> _continue() async {
    await PreferencesService().saveAll({'currency': _selected});
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const MeasurementUnitScreen()));
  }

  @override
  Widget build(BuildContext context) => SetupScaffold(
        step: 3,
        title: 'Select your currency',
        subtitle: 'Prices, collections and reports will use this currency.',
        bottom: AppButton(label: 'Continue', onPressed: _continue),
        child: Column(children: _currencies.map((item) {
          final selected = _selected == item.$1;
          return GestureDetector(
            onTap: () => setState(() => _selected = item.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(bottom: 11),
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
              decoration: BoxDecoration(color: selected ? AppColors.sand.withValues(alpha: .55) : AppColors.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: selected ? AppColors.brown : AppColors.border)),
              child: Row(children: [
                Container(width: 48, height: 48, alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)), child: Text(item.$2, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.brown))),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.$3, style: const TextStyle(fontWeight: FontWeight.w800)), Text(item.$1, style: const TextStyle(fontSize: 11, color: AppColors.muted))])),
                Icon(selected ? FontAwesomeIcons.circleCheck : FontAwesomeIcons.circle, color: selected ? AppColors.brown : AppColors.taupe),
              ]),
            ),
          );
        }).toList()),
      );
}
,'US Dollar'),('AED','د.إ','UAE Dirham'),('GBP','£','British Pound'),('EUR','€','Euro')];

  Future<void> _continue() async {
    await PreferencesService().saveAll({'currency': _selected});
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const MeasurementUnitScreen()));
  }

  @override
  Widget build(BuildContext context) => SetupScaffold(
        step: 3,
        title: 'Select your currency',
        subtitle: 'Prices, collections and reports will use this currency.',
        bottom: AppButton(label: 'Continue', onPressed: _continue),
        child: Column(children: _currencies.map((item) {
          final selected = _selected == item.$1;
          return GestureDetector(
            onTap: () => setState(() => _selected = item.$1),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(bottom: 11),
              padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 16),
              decoration: BoxDecoration(color: selected ? AppColors.sand.withValues(alpha: .55) : AppColors.surface, borderRadius: BorderRadius.circular(17), border: Border.all(color: selected ? AppColors.brown : AppColors.border)),
              child: Row(children: [
                Container(width: 48, height: 48, alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)), child: Text(item.$2, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.brown))),
                const SizedBox(width: 14),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.$3, style: const TextStyle(fontWeight: FontWeight.w800)), Text(item.$1, style: const TextStyle(fontSize: 11, color: AppColors.muted))])),
                Icon(selected ? FontAwesomeIcons.circleCheck : FontAwesomeIcons.circle, color: selected ? AppColors.brown : AppColors.taupe),
              ]),
            ),
          );
        }).toList()),
      );
}
