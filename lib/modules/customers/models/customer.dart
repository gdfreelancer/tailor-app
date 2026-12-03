import '../../measurements/models/measurement_profile.dart';

class Customer {
  Customer({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.address = '',
    this.notes = '',
    DateTime? createdAt,
    List<MeasurementProfile>? measurements,
  })  : createdAt = createdAt ?? DateTime.now(),
        measurements = measurements ?? [];

  final String id;
  String name;
  String phone;
  String email;
  String address;
  String notes;
  final DateTime createdAt;
  final List<MeasurementProfile> measurements;
}
