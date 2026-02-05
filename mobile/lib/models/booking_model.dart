import 'vehicle_model.dart';

class Booking {
  final String id;
  final String serviceType;
  final String status;
  final DateTime serviceDate;
  final String location;
  final Vehicle vehicle;

  Booking({
    required this.id,
    required this.serviceType,
    required this.status,
    required this.serviceDate,
    required this.location,
    required this.vehicle,
  });

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'],
      serviceType: json['service_type'],
      status: json['status'],
      serviceDate: DateTime.parse(json['service_date']),
      location: json['location'] ?? '',
      vehicle: Vehicle.fromJson(json['vehicle']),
    );
  }
}
