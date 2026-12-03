import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../widgets/setup_scaffold.dart';
import 'currency_selection_screen.dart';

class LanguageSelectionScreen extends StatefulWidget {
  const LanguageSelectionScreen({super.key});
  @override
  State<LanguageSelectionScreen> createState() => _LanguageSelectionScreenState();
}

class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String _selected = 'en';
  @override void initState() { super.initState(); _loadSelection(); }
  Future<void> _loadSelection() async { final value = await PreferencesService().read<String>('language'); if (mounted && value != null) setState(() => _selected = value); }
  final _languages = const [('en','English','English'),('hi','हिन्दी','Hindi'),('gu','ગુજરાતી','Gujarati')];

  Future<void> _continue() async {
    await PreferencesService().saveAll({'language': _selected});
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const CurrencySelectionScreen()));
  }

  @override
  Widget build(BuildContext context) => SetupScaffold(
        step: 2,
        title: 'Choose your language',
        subtitle: 'Select the language you feel most comfortable using.',
        bottom: AppButton(label: 'Continue', onPressed: _continue),
        child: Column(
          children: _languages.map((item) {
            final selected = _selected == item.$1;
            return GestureDetector(
              onTap: () => setState(() => _selected = item.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(17),
                decoration: BoxDecoration(
                  color: selected ? AppColors.sand.withValues(alpha: .55) : AppColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: selected ? AppColors.brown : AppColors.border, width: selected ? 1.5 : 1),
                ),
                child: Row(children: [
                  Container(width: 46, height: 46, alignment: Alignment.center, decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)), child: Text(item.$2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17))),
                  const SizedBox(width: 14),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(item.$3, style: const TextStyle(fontWeight: FontWeight.w800)), Text(item.$2, style: const TextStyle(color: AppColors.muted, fontSize: 12))])),
                  FaIcon(selected ? FontAwesomeIcons.circleDot : FontAwesomeIcons.circle, color: selected ? AppColors.brown : AppColors.taupe),
                ]),
              ),
            );
          }).toList(),
        ),
      );
}
