import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../modules/splash/screens/splash_screen.dart';
import '../modules/onboarding/screens/onboarding_screen.dart';
import '../modules/setup/screens/shop_setup_screen.dart';
import '../modules/setup/screens/language_selection_screen.dart';
import '../modules/setup/screens/currency_selection_screen.dart';
import '../modules/setup/screens/measurement_unit_screen.dart';
import '../modules/setup/screens/business_preferences_screen.dart';
import '../modules/dashboard/screens/dashboard_screen.dart';
import '../modules/settings/screens/settings_screen.dart';
import '../core/services/preferences_service.dart';

class TailorApp extends StatefulWidget {
  const TailorApp({super.key});

  @override
  State<TailorApp> createState() => _TailorAppState();
}

class _TailorAppState extends State<TailorApp> {
  final PreferencesService _preferences = PreferencesService();
  bool _splashFinished = false;
  bool _setupComplete = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final complete = await _preferences.isSetupComplete();
    if (!mounted) return;
    setState(() {
      _setupComplete = complete;
      _loading = false;
    });
  }

  void _finishSetup() {
    setState(() => _setupComplete = true);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tailor Wala',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: _loading
          ? const _LoadingScreen()
          : !_splashFinished
              ? SplashScreen(onFinished: () => setState(() => _splashFinished = true))
              : _setupComplete
                  ? DashboardScreen(onOpenSettings: _openSettings)
                  : OnboardingScreen(
                      onContinue: () => _push(const ShopSetupScreen()),
                    ),
    );
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const SettingsScreen()),
    );
  }

  void _push(Widget screen) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => screen,
      ),
    ).then((_) async {
      final complete = await _preferences.isSetupComplete();
      if (!mounted) return;
      if (complete) _finishSetup();
    });
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) => const Scaffold(
        backgroundColor: Color(0xFFF6EDE1),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF915538))),
      );
}
