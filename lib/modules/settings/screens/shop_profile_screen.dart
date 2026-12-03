import 'package:flutter/material.dart';
import '../../../core/services/preferences_service.dart';
import '../../../core/theme/app_colors.dart';
class ShopProfileScreen extends StatefulWidget {
  const ShopProfileScreen({super.key});
  @override State<ShopProfileScreen> createState() => _ShopProfileScreenState();
}
class _ShopProfileScreenState extends State<ShopProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _shop = TextEditingController(), _owner = TextEditingController(), _phone = TextEditingController(), _address = TextEditingController();
  bool _loading = true;
  @override void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    final values = await PreferencesService().readAll();
    if (!mounted) return;
    _shop.text = values['shopName'] ?? ''; _owner.text = values['ownerName'] ?? ''; _phone.text = values['phone'] ?? ''; _address.text = values['shopAddress'] ?? '';
    setState(() => _loading = false);
  }
  @override void dispose() { _shop.dispose(); _owner.dispose(); _phone.dispose(); _address.dispose(); super.dispose(); }
  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    await PreferencesService().saveAll({'shopName':_shop.text.trim(),'ownerName':_owner.text.trim(),'phone':_phone.text.trim(),'shopAddress':_address.text.trim()});
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Shop profile updated.')));
    Navigator.pop(context, true);
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Shop profile', style: TextStyle(fontWeight: FontWeight.w900))),
    body: _loading ? const Center(child: CircularProgressIndicator()) : Form(key: _formKey, child: ListView(padding: const EdgeInsets.all(20), children: [
      Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: AppColors.sand.withValues(alpha:.4), borderRadius: BorderRadius.circular(17)), child: const Text('Update the details used to personalize your shop workspace and documents.', style: TextStyle(fontSize: 11, height: 1.5, color: AppColors.deepBrown))),
      const SizedBox(height: 18),
      TextFormField(controller: _shop, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText:'Shop name'), validator:(v)=>v==null||v.trim().isEmpty?'Enter shop name':null),
      const SizedBox(height: 12),
      TextFormField(controller: _owner, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText:'Owner name'), validator:(v)=>v==null||v.trim().isEmpty?'Enter owner name':null),
      const SizedBox(height: 12),
      TextFormField(controller: _phone, keyboardType:TextInputType.phone, textInputAction:TextInputAction.next, decoration:const InputDecoration(labelText:'Mobile number'), validator:(v)=>v==null||v.trim().length<10?'Enter a valid mobile number':null),
      const SizedBox(height: 12),
      TextFormField(controller: _address, maxLines:3, decoration:const InputDecoration(labelText:'Shop address')),
      const SizedBox(height: 24),
      SizedBox(height:52, child:ElevatedButton(onPressed:_save, child:const Text('Save shop profile'))),
    ])),
  );
}
