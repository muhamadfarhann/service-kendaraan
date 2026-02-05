class ServiceRecord {
  final String id;
  final String bookingId;
  final String? mekanikId;
  final double totalCost;
  final String notes;
  final List<ServiceItem> items;
  final List<ServicePhoto> photos;
  final DateTime createdAt;

  ServiceRecord({
    required this.id,
    required this.bookingId,
    this.mekanikId,
    required this.totalCost,
    required this.notes,
    required this.items,
    required this.photos,
    required this.createdAt,
  });

  factory ServiceRecord.fromJson(Map<String, dynamic> json) {
    return ServiceRecord(
      id: json['id'],
      bookingId: json['booking_id'],
      mekanikId: json['mekanik_id'],
      totalCost: (json['total_cost'] as num).toDouble(),
      notes: json['notes'] ?? '',
      items: (json['items'] as List?)?.map((e) => ServiceItem.fromJson(e)).toList() ?? [],
      photos: (json['photos'] as List?)?.map((e) => ServicePhoto.fromJson(e)).toList() ?? [],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}

class ServiceItem {
  final String itemName;
  final int quantity;
  final double price;

  ServiceItem({required this.itemName, required this.quantity, required this.price});

  factory ServiceItem.fromJson(Map<String, dynamic> json) {
    return ServiceItem(
      itemName: json['item_name'],
      quantity: json['quantity'],
      price: (json['price'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'item_name': itemName,
    'quantity': quantity,
    'price': price,
  };
}

class ServicePhoto {
  final String photoUrl;
  final String type;

  ServicePhoto({required this.photoUrl, required this.type});

  factory ServicePhoto.fromJson(Map<String, dynamic> json) {
    return ServicePhoto(
      photoUrl: json['photo_url'],
      type: json['type'],
    );
  }
}
