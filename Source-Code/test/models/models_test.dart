import 'package:flutter_test/flutter_test.dart';
import 'package:servora/models/booking.dart';
import 'package:servora/models/service_item.dart';

void main() {
  test('ServiceItem serializes and deserializes correctly', () {
    const item = ServiceItem(
      id: 'srv_1',
      title: 'Home Cleaning',
      category: 'Cleaning',
      description: 'Deep kitchen and living room cleaning.',
      price: 75.0,
      durationMinutes: 90,
      rating: 4.8,
    );

    final json = item.toJson();
    final restored = ServiceItem.fromJson(json);

    expect(restored.id, item.id);
    expect(restored.title, item.title);
    expect(restored.category, item.category);
    expect(restored.price, item.price);
    expect(restored.durationMinutes, item.durationMinutes);
    expect(restored.rating, item.rating);
  });

  test('Booking serializes and deserializes correctly', () {
    final scheduledAt = DateTime(2026, 12, 30, 10, 30);
    final booking = Booking(
      id: 'bk_1',
      serviceId: 'srv_1',
      customerName: 'Alex',
      scheduledAt: scheduledAt,
      status: BookingStatus.confirmed,
      notes: 'Ring bell',
    );

    final json = booking.toJson();
    final restored = Booking.fromJson(json);

    expect(restored.id, booking.id);
    expect(restored.serviceId, booking.serviceId);
    expect(restored.customerName, booking.customerName);
    expect(restored.scheduledAt, scheduledAt);
    expect(restored.status, BookingStatus.confirmed);
    expect(restored.notes, 'Ring bell');
  });
}
