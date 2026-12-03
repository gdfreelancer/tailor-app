class MeasurementProfile {
  MeasurementProfile({
    required this.id,
    required this.customerId,
    required this.garment,
    required this.unit,
    required this.values,
    this.notes = '',
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  final String id;
  final String customerId;
  final String garment;
  final String unit;
  final Map<String, double> values;
  final String notes;
  final DateTime createdAt;
}
