import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../services/reminder_store.dart';

class ReminderFormScreen extends StatefulWidget {
  const ReminderFormScreen({super.key});
  @override State<ReminderFormScreen> createState() => _ReminderFormScreenState();
}
class _ReminderFormScreenState extends State<ReminderFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController(), _note = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(hours: 1));
  TimeOfDay _time = TimeOfDay.fromDateTime(DateTime.now().add(const Duration(hours: 1)));
  @override void dispose() { _title.dispose(); _note.dispose(); super.dispose(); }
  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final due = DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);
    if (due.isBefore(DateTime.now())) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Choose a future date and time.'))); return; }
    ReminderStore.instance.add(title: _title.text.trim(), note: _note.text.trim(), dueAt: due);
    Navigator.pop(context, true);
  }
  @override Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('New reminder', style: TextStyle(fontWeight: FontWeight.w900))),
    body: Form(key: _formKey, child: ListView(padding: const EdgeInsets.all(20), children: [
      TextFormField(controller: _title, textInputAction: TextInputAction.next, decoration: const InputDecoration(labelText: 'Reminder title', hintText: 'e.g. Call customer for fitting'), validator: (v) => v == null || v.trim().isEmpty ? 'Enter a reminder title' : null),
      const SizedBox(height: 13),
      TextFormField(controller: _note, maxLines: 3, decoration: const InputDecoration(labelText: 'Notes (optional)')),
      const SizedBox(height: 18),
      _choice(FontAwesomeIcons.calendarDays, 'Date', '${_date.day.toString().padLeft(2,'0')}/${_date.month.toString().padLeft(2,'0')}/${_date.year}', () async {
        final value = await showDatePicker(context: context, initialDate: _date.isBefore(DateTime.now()) ? DateTime.now() : _date, firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 3650)));
        if (value != null) setState(() => _date = value);
      }),
      const SizedBox(height: 10),
      _choice(FontAwesomeIcons.clock, 'Time', _time.format(context), () async {
        final value = await showTimePicker(context: context, initialTime: _time);
        if (value != null) setState(() => _time = value);
      }),
      const SizedBox(height: 26),
      SizedBox(height: 52, child: ElevatedButton(onPressed: _save, child: const Text('Save reminder'))),
    ])),
  );
  Widget _choice(FaIconData icon, String title, String value, VoidCallback onTap) => ListTile(
    onTap: onTap, tileColor: AppColors.surface, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15), side: const BorderSide(color: AppColors.border)),
    leading: FaIcon(icon, color: AppColors.brown, size: 16), title: Text(title, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
    subtitle: Text(value, style: const TextStyle(fontWeight: FontWeight.w800)), trailing: const FaIcon(FontAwesomeIcons.chevronRight, size: 12),
  );
}
