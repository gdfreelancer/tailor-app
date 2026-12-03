import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../setup/screens/language_selection_screen.dart';
import '../../setup/screens/currency_selection_screen.dart';
import '../../setup/screens/measurement_unit_screen.dart';
import '../../setup/screens/business_preferences_screen.dart';
import 'shop_profile_screen.dart';
import '../../reminders/screens/reminders_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.onResetSetup});
  final Future<void> Function()? onResetSetup;
  @override State<SettingsScreen> createState() => _SettingsScreenState();
}
class _SettingsScreenState extends State<SettingsScreen> {
  String _shopName = 'Tailor Wala';
  @override void initState() { super.initState(); _loadShopName(); }
  Future<void> _loadShopName() async { final value = await PreferencesService().read<String>('shopName'); if (mounted) setState(() => _shopName = value ?? _shopName); }
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w900))),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(color: AppColors.deepBrown, borderRadius: BorderRadius.circular(22)),
              child: Row(children: [
                const FaIcon(FontAwesomeIcons.shop, color: Color(0xFFEAD6C2), size: 25),
                const SizedBox(width: 14),
                Expanded(child: Text('$_shopName\nPersonalize your shop workspace', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, height: 1.5))),
              ]),
            ),
            const SizedBox(height: 22),
            const Text('SHOP PROFILE', style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: AppColors.muted, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            _SettingTile(icon: FontAwesomeIcons.store, title: 'Shop profile', subtitle: 'Update shop name, owner and contact details', onTap: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopProfileScreen())); await _loadShopName(); }),
            _SettingTile(icon: FontAwesomeIcons.bell, title: 'Reminders', subtitle: 'Delivery, payment and personal reminders', onTap: () => _open(context, const RemindersScreen())),
            const SizedBox(height: 22),
            const Text('PREFERENCES', style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: AppColors.muted, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            _SettingTile(icon: FontAwesomeIcons.language, title: 'Language', subtitle: 'English, Hindi or Gujarati', onTap: () => _open(context, const LanguageSelectionScreen())),
            _SettingTile(icon: FontAwesomeIcons.coins, title: 'Currency', subtitle: 'Choose the shop currency', onTap: () => _open(context, const CurrencySelectionScreen())),
            _SettingTile(icon: FontAwesomeIcons.ruler, title: 'Measurement units', subtitle: 'Inches or centimeters', onTap: () => _open(context, const MeasurementUnitScreen())),
            _SettingTile(icon: FontAwesomeIcons.sliders, title: 'Business preferences', subtitle: 'Order prefix, reminders and working days', onTap: () => _open(context, const BusinessPreferencesScreen(isEditing: true))),
            const SizedBox(height: 22),
            const Text('APP INFORMATION', style: TextStyle(fontSize: 10, letterSpacing: 1.5, color: AppColors.muted, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            const _SettingTile(icon: FontAwesomeIcons.wifi, title: 'Offline mode', subtitle: 'Core workspace does not require internet'),
            const _SettingTile(icon: FontAwesomeIcons.shieldHalved, title: 'Preference security', subtitle: 'Settings are stored securely on this device'),
            const _SettingTile(icon: FontAwesomeIcons.code, title: 'Version', subtitle: '1.0.0'),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () async {
                if (widget.onResetSetup != null) {
                  await widget.onResetSetup!();
                } else {
                  await PreferencesService().resetSetup();
                  if (context.mounted) {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                  }
                }
              },
              child: const Text('Reset onboarding setup', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      );

  static void _open(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}

class _SettingTile extends StatelessWidget {
  const _SettingTile({required this.icon, required this.title, required this.subtitle, this.onTap});
  final FaIconData icon; final String title; final String subtitle; final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        leading: Container(width: 42, height: 42, decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(14)), child: FaIcon(icon, size: 16, color: AppColors.brown)),
        title: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 10, color: AppColors.muted)),
        trailing: const FaIcon(FontAwesomeIcons.chevronRight, size: 12, color: AppColors.taupe),
      );
}
