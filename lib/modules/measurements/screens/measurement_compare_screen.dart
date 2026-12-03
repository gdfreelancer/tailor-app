import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../models/measurement_profile.dart';

class MeasurementCompareScreen extends StatelessWidget {
  const MeasurementCompareScreen({super.key, required this.first, required this.second});
  final MeasurementProfile first;
  final MeasurementProfile second;

  @override
  Widget build(BuildContext context) {
    final keys = {...first.values.keys, ...second.values.keys}.toList()..sort();
    return Scaffold(
      appBar: AppBar(title: const Text('Compare measurements', style: TextStyle(fontWeight: FontWeight.w900))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Row(children: [
          Expanded(child: _header(first, 'Earlier')),
          const SizedBox(width: 10),
          Expanded(child: _header(second, 'Latest')),
        ]),
        const SizedBox(height: 16),
        ...keys.map((key) {
          final a = first.values[key];
          final b = second.values[key];
          final comparableA = a == null ? null : _convert(a, first.unit, second.unit);
          final diff = comparableA == null || b == null ? null : b - comparableA;
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
            child: Row(children: [
              Expanded(flex: 3, child: Text(key, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800))),
              Expanded(child: Text(a == null ? '—' : '${a.toStringAsFixed(1)} ${first.unit}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 10, color: AppColors.muted))),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text(b == null ? '—' : '${b.toStringAsFixed(1)} ${second.unit}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900)),
                if (diff != null) Text('${diff > 0 ? '+' : ''}${diff.toStringAsFixed(1)} ${second.unit}', style: TextStyle(fontSize: 9, color: diff.abs() < .05 ? AppColors.muted : AppColors.olive)),
              ])),
            ]),
          );
        }),
      ]),
    );
  }

  Widget _header(MeasurementProfile p, String label) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: AppColors.sand.withValues(alpha: .5), borderRadius: BorderRadius.circular(15)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: const TextStyle(fontSize: 9, color: AppColors.muted, fontWeight: FontWeight.w800)),
      const SizedBox(height: 5),
      Text(p.garment, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
      Text('${p.createdAt.day}/${p.createdAt.month}/${p.createdAt.year}', style: const TextStyle(fontSize: 9, color: AppColors.muted)),
    ]),
  );

  double _convert(double value, String from, String to) {
    if (from == to) return value;
    return from == 'in' ? value * 2.54 : value / 2.54;
  }
}
