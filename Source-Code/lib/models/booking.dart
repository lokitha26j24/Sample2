enum BookingStatus { pending, confirmed, completed, cancelled }

class Booking {
  const Booking({
    required this.id,
    required this.serviceId,
    required this.customerName,
    required this.scheduledAt,
    this.status = BookingStatus.pending,
    this.notes = '',
  });

  final String id;
  final String serviceId;
  final String customerName;
  final DateTime scheduledAt;
  final BookingStatus status;
  final String notes;

  Booking copyWith({
    String? id,
    String? serviceId,
    String? customerName,
    DateTime? scheduledAt,
    BookingStatus? status,
    String? notes,
  }) {
    return Booking(
      id: id ?? this.id,
      serviceId: serviceId ?? this.serviceId,
      customerName: customerName ?? this.customerName,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      status: status ?? this.status,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'serviceId': serviceId,
      'customerName': customerName,
      'scheduledAt': scheduledAt.toIso8601String(),
      'status': status.name,
      'notes': notes,
    };
  }

  factory Booking.fromJson(Map<String, dynamic> json) {
    return Booking(
      id: json['id'] as String,
      serviceId: json['serviceId'] as String,
      customerName: json['customerName'] as String,
      scheduledAt: DateTime.parse(json['scheduledAt'] as String),
      status: BookingStatus.values.firstWhere(
        (BookingStatus value) => value.name == json['status'],
        orElse: () => BookingStatus.pending,
      ),
      notes: json['notes'] as String? ?? '',
    );
  }
}
