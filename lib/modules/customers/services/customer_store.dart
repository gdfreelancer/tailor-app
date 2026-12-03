import '../models/customer.dart';
import '../../measurements/models/measurement_profile.dart';

class CustomerStore {
  CustomerStore._();
  static final CustomerStore instance = CustomerStore._();

  final List<Customer> _customers = [];
  List<Customer> get customers => List.unmodifiable(_customers);

  String _newId() => 'CUS-${DateTime.now().microsecondsSinceEpoch.toString().substring(8)}';

  Customer addCustomer({
    required String name,
    required String phone,
    String email = '',
    String address = '',
    String notes = '',
  }) {
    final customer = Customer(
      id: _newId(),
      name: name,
      phone: phone,
      email: email,
      address: address,
      notes: notes,
    );
    _customers.insert(0, customer);
    return customer;
  }

  void updateCustomer(Customer customer, {
    required String name,
    required String phone,
    String email = '',
    String address = '',
    String notes = '',
  }) {
    customer
      ..name = name
      ..phone = phone
      ..email = email
      ..address = address
      ..notes = notes;
  }

  void deleteCustomer(Customer customer) => _customers.removeWhere((item) => item.id == customer.id);

  Customer? find(String id) {
    for (final customer in _customers) {
      if (customer.id == id) return customer;
    }
    return null;
  }

  void addMeasurement(MeasurementProfile profile) {
    find(profile.customerId)?.measurements.insert(0, profile);
  }

  void deleteMeasurement(Customer customer, MeasurementProfile profile) {
    customer.measurements.removeWhere((item) => item.id == profile.id);
  }
}
