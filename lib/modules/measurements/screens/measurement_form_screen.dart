import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/app_button.dart';
import '../../customers/services/customer_store.dart';
import '../data/measurement_templates.dart';
import '../models/measurement_profile.dart';

class MeasurementFormScreen extends StatefulWidget {
  const MeasurementFormScreen({super.key, required this.customerId, this.profile});
  final String customerId;
  final MeasurementProfile? profile;
  @override
  State<MeasurementFormScreen> createState() => _MeasurementFormScreenState();
}

class _MeasurementFormScreenState extends State<MeasurementFormScreen> {
  final _key = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final _notes = TextEditingController();
  final _customName = TextEditingController();
  String _garment = 'Shirt';
  String _unit = 'in';
  List<String> _fields = [];

  @override
  void initState() {
    super.initState();
    final existing = widget.profile;
    _garment = existing?.garment ?? 'Shirt';
    _unit = existing?.unit ?? 'in';
    _notes.text = existing?.notes ?? '';
    _fields = [...MeasurementTemplates.fields[_garment]!];
    for (final field in _fields) {
      _controllers[field] = TextEditingController(text: existing?.values[field]?.toString() ?? '');
    }
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) { controller.dispose(); }
    _notes.dispose(); _customName.dispose(); super.dispose();
  }

  void _changeGarment(String? value) {
    if (value == null || value == _garment) return;
    setState(() {
      _garment = value;
      for (final controller in _controllers.values) { controller.dispose(); }
      _controllers.clear();
      _fields = [...MeasurementTemplates.fields[value]!];
      for (final field in _fields) { _controllers[field] = TextEditingController(); }
    });
  }

  void _addCustomField() {
    final name = _customName.text.trim();
    if (name.isEmpty || _fields.any((field) => field.toLowerCase() == name.toLowerCase())) return;
    setState(() {
      _fields.add(name);
      _controllers[name] = TextEditingController();
      _customName.clear();
    });
  }

  void _save() {
    FocusScope.of(context).unfocus();
    if (!_key.currentState!.validate()) return;
    final values = <String, double>{};
    for (final field in _fields) {
      final value = double.tryParse(_controllers[field]!.text.trim());
      if (value != null) values[field] = value;
    }
    if (values.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter at least one measurement.')));
      return;
    }
    final existing = widget.profile;
    final profile = MeasurementProfile(
      id: existing?.id ?? 'MEA-${DateTime.now().microsecondsSinceEpoch}',
      customerId: widget.customerId,
      garment: _garment,
      unit: _unit,
      values: values,
      notes: _notes.text.trim(),
    );
    final customer = CustomerStore.instance.find(widget.customerId);
    if (customer == null) return;
    if (existing != null) {
      final index = customer.measurements.indexWhere((item) => item.id == existing.id);
      if (index >= 0) customer.measurements[index] = profile;
    } else {
      CustomerStore.instance.addMeasurement(profile);
    }
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.profile == null ? 'New measurements' : 'Edit measurements', style: const TextStyle(fontWeight: FontWeight.w900))),
    body: Form(key: _key, child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 30), children: [
      const Text('GARMENT TYPE', style: TextStyle(fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w900, color: AppColors.muted)),
      const SizedBox(height: 9),
      DropdownButtonFormField<String>(
        value: _garment,
        decoration: const InputDecoration(prefixIcon: Icon(FontAwesomeIcons.shirt, size: 15)),
        items: MeasurementTemplates.fields.keys.map((item) => DropdownMenuItem(value: item, child: Text(item))).toList(),
        onChanged: _changeGarment,
      ),
      const SizedBox(height: 18),
      Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .4), borderRadius: BorderRadius.circular(16)), child: Row(children: [
        const Expanded(child: Text('Measurement values', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14))),
        SegmentedButton<String>(
          segments: const [ButtonSegment(value: 'in', label: Text('in')), ButtonSegment(value: 'cm', label: Text('cm'))],
          selected: {_unit},
          onSelectionChanged: (value) => setState(() => _unit = value.first),
          style: const ButtonStyle(visualDensity: VisualDensity.compact, textStyle: WidgetStatePropertyAll(TextStyle(fontSize: 10, fontWeight: FontWeight.w800))),
        ),
      ])),
      const SizedBox(height: 13),
      ..._fields.map((field) => Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: TextFormField(
          controller: _controllers[field],
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          textInputAction: TextInputAction.next,
          decoration: InputDecoration(labelText: field, hintText: 'Enter ${field.toLowerCase()}'),
          validator: (value) {
            if (value == null || value.trim().isEmpty) return null;
            return double.tryParse(value.trim()) == null || double.parse(value.trim()) <= 0 ? 'Enter a valid positive measurement' : null;
          },
        ),
      )),
      Row(children: [
        Expanded(child: TextField(controller: _customName, decoration: const InputDecoration(labelText: 'Custom measurement field', hintText: 'e.g. Pocket depth'))),
        const SizedBox(width: 8),
        IconButton.filled(onPressed: _addCustomField, style: IconButton.styleFrom(backgroundColor: AppColors.brown, foregroundColor: Colors.white), icon: const Icon(FontAwesomeIcons.plus, size: 13)),
      ]),
      const SizedBox(height: 15),
      TextFormField(controller: _notes, maxLines: 3, decoration: const InputDecoration(labelText: 'Fitting notes', hintText: 'Add any special instructions')),
      const SizedBox(height: 20),
      AppButton(label: widget.profile == null ? 'Save measurements' : 'Update measurements', onPressed: _save, icon: const Icon(FontAwesomeIcons.check, size: 14, color: Colors.white)),
    ])),
  );
}
