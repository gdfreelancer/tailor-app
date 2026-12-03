import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../widgets/setup_scaffold.dart';
import 'business_preferences_screen.dart';

class MeasurementUnitScreen extends StatefulWidget {
  const MeasurementUnitScreen({super.key});
  @override
  State<MeasurementUnitScreen> createState() => _MeasurementUnitScreenState();
}

class _MeasurementUnitScreenState extends State<MeasurementUnitScreen> {
  String _unit = 'in';
  @override void initState() { super.initState(); _loadSelection(); }
  Future<void> _loadSelection() async { final value = await PreferencesService().read<String>('measurementUnit'); if (mounted && value != null) setState(() => _unit = value); }
  Future<void> _continue() async {
    await PreferencesService().saveAll({'measurementUnit': _unit});
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const BusinessPreferencesScreen()));
  }

  @override
  Widget build(BuildContext context) => SetupScaffold(
        step: 4,
        title: 'Measurement units',
        subtitle: 'Choose how garment measurements should be displayed.',
        bottom: AppButton(label: 'Continue', onPressed: _continue),
        child: Column(children: [
          _unitCard('in', 'Inches', 'Commonly used by tailoring shops', 'in'),
          _unitCard('cm', 'Centimeters', 'Metric measurement format', 'cm'),
        ]),
      );

  Widget _unitCard(String value, String title, String subtitle, String symbol) {
    final selected = _unit == value;
    return GestureDetector(
      onTap: () => setState(() => _unit = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: selected ? AppColors.sand.withValues(alpha: .55) : AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: selected ? AppColors.brown : AppColors.border, width: selected ? 1.5 : 1)),
        child: Row(children: [
          Container(width: 58, height: 58, alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(17)), child: Text(symbol, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.brown))),
          const SizedBox(width: 15),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: AppColors.muted, fontSize: 12))])),
          FaIcon(selected ? FontAwesomeIcons.circleDot : FontAwesomeIcons.circle, color: AppColors.brown),
        ]),
      ),
    );
  }
}
