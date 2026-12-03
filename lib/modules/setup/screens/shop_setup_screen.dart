import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../widgets/setup_scaffold.dart';
import 'language_selection_screen.dart';

class ShopSetupScreen extends StatefulWidget {
  const ShopSetupScreen({super.key});
  @override
  State<ShopSetupScreen> createState() => _ShopSetupScreenState();
}

class _ShopSetupScreenState extends State<ShopSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shop = TextEditingController();
  final _owner = TextEditingController();
  final _phone = TextEditingController();
  final _address = TextEditingController();

  @override
  void dispose() {
    _shop.dispose(); _owner.dispose(); _phone.dispose(); _address.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    await PreferencesService().saveAll({
      'shopName': _shop.text.trim(),
      'ownerName': _owner.text.trim(),
      'phone': _phone.text.trim(),
      'shopAddress': _address.text.trim(),
    });
    if (!mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => const LanguageSelectionScreen()));
  }

  @override
  Widget build(BuildContext context) => SetupScaffold(
        step: 1,
        title: 'Let’s set up your shop',
        subtitle: 'A few details will help personalize your tailoring workspace.',
        bottom: AppButton(label: 'Continue', onPressed: _continue),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .45), borderRadius: BorderRadius.circular(20)),
                child: const Row(children: [
                  FaIcon(FontAwesomeIcons.store, color: AppColors.brown, size: 26),
                  SizedBox(width: 14),
                  Expanded(child: Text('Your shop profile\nYou can update these details anytime.', style: TextStyle(fontSize: 12, height: 1.5, color: AppColors.deepBrown))),
                ]),
              ),
              const SizedBox(height: 22),
              _field(_shop, 'Shop name', 'e.g. Royal Tailors', required: true),
              _field(_owner, 'Owner name', 'Enter owner name', required: true),
              _field(_phone, 'Mobile number', '10-digit mobile number', keyboard: TextInputType.phone, required: true, validator: (v) => v == null || v.trim().length < 10 ? 'Enter a valid mobile number' : null),
              _field(_address, 'Shop address', 'Area, city (optional)', maxLines: 2),
            ],
          ),
        ),
      );

  Widget _field(TextEditingController controller, String label, String hint, {bool required = false, TextInputType? keyboard, int maxLines = 1, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboard,
        maxLines: maxLines,
        textInputAction: TextInputAction.next,
        validator: validator ?? (required ? (v) => v == null || v.trim().isEmpty ? 'This field is required' : null : null),
        decoration: InputDecoration(labelText: label, hintText: hint),
      ),
    );
  }
}
