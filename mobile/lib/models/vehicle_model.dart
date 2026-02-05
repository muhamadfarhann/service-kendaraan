class Vehicle {
  final String id;
  final String brand;
  final String type;
  final int year;
  final String plateNumber;
  final int lastKM;

  Vehicle({
    required this.id,
    required this.brand,
    required this.type,
    required this.year,
    required this.plateNumber,
    required this.lastKM,
  });

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'],
      brand: json['brand'],
      type: json['type'],
      year: json['year'],
      plateNumber: json['plate_number'],
      lastKM: json['last_km'],
    );
  }
}
