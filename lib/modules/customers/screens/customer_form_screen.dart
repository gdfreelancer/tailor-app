import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../models/customer.dart';
import '../services/customer_store.dart';

class CustomerFormScreen extends StatefulWidget {
  const CustomerFormScreen({super.key, this.customer});
  final Customer? customer;
  @override
  State<CustomerFormScreen> createState() => _CustomerFormScreenState();
}

class _CustomerFormScreenState extends State<CustomerFormScreen> {
  final _key = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _email;
  late final TextEditingController _address;
  late final TextEditingController _notes;

  @override
  void initState() {
    super.initState();
    final customer = widget.customer;
    _name = TextEditingController(text: customer?.name ?? '');
    _phone = TextEditingController(text: customer?.phone ?? '');
    _email = TextEditingController(text: customer?.email ?? '');
    _address = TextEditingController(text: customer?.address ?? '');
    _notes = TextEditingController(text: customer?.notes ?? '');
  }

  @override
  void dispose() { _name.dispose(); _phone.dispose(); _email.dispose(); _address.dispose(); _notes.dispose(); super.dispose(); }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_key.currentState!.validate()) return;
    final store = CustomerStore.instance;
    if (widget.customer == null) {
      store.addCustomer(name: _name.text.trim(), phone: _phone.text.trim(), email: _email.text.trim(), address: _address.text.trim(), notes: _notes.text.trim());
    } else {
      store.updateCustomer(widget.customer!, name: _name.text.trim(), phone: _phone.text.trim(), email: _email.text.trim(), address: _address.text.trim(), notes: _notes.text.trim());
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.customer == null ? 'Add customer' : 'Edit customer', style: const TextStyle(fontWeight: FontWeight.w900))),
    body: Form(key: _key, child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 24), children: [
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .45), borderRadius: BorderRadius.circular(18)), child: const Row(children: [
        FaIcon(FontAwesomeIcons.addressCard, color: AppColors.brown, size: 23),
        SizedBox(width: 12),
        Expanded(child: Text('Customer profile\nKeep contact details and tailoring notes together.', style: TextStyle(fontSize: 12, height: 1.5, color: AppColors.deepBrown))),
      ])),
      const SizedBox(height: 22),
      _field(_name, 'Customer name *', 'Full name', required: true, icon: FontAwesomeIcons.user),
      _field(_phone, 'Mobile number *', 'Contact number', required: true, keyboard: TextInputType.phone, icon: FontAwesomeIcons.phone, validator: (v) => v == null || v.trim().length < 7 ? 'Enter a valid contact number' : null),
      _field(_email, 'Email address', 'name@example.com', keyboard: TextInputType.emailAddress, icon: FontAwesomeIcons.envelope),
      _field(_address, 'Address', 'Customer address', maxLines: 2, icon: FontAwesomeIcons.locationDot),
      _field(_notes, 'Notes', 'Style preferences, fitting notes, etc.', maxLines: 4, icon: FontAwesomeIcons.noteSticky),
      const SizedBox(height: 12),
      AppButton(label: widget.customer == null ? 'Save customer' : 'Save changes', onPressed: _save, icon: const FaIcon(FontAwesomeIcons.check, size: 14, color: Colors.white)),
    ])),
  );

  Widget _field(TextEditingController controller, String label, String hint, {bool required = false, TextInputType? keyboard, int maxLines = 1, FaIconData? icon, String? Function(String?)? validator}) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      controller: controller,
      keyboardType: keyboard,
      maxLines: maxLines,
      textInputAction: maxLines > 1 ? TextInputAction.newline : TextInputAction.next,
      validator: validator ?? (required ? (v) => v == null || v.trim().isEmpty ? 'This field is required' : null : null),
      decoration: InputDecoration(labelText: label, hintText: hint, prefixIcon: icon == null ? null : FaIcon(icon, size: 15, color: AppColors.muted)),
    ),
  );
}
