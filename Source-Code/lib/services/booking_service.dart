import '../models/booking.dart';
import '../repositories/booking_repository.dart';

class BookingService {
  BookingService(this._repository);

  final BookingRepository _repository;

  Future<List<Booking>> loadBookings() => _repository.fetchBookings();

  Future<Booking> createBooking({
    required String serviceId,
    required String customerName,
    required DateTime scheduledAt,
    String notes = '',
  }) async {
    if (customerName.trim().isEmpty) {
      throw ArgumentError('Customer name cannot be empty.');
    }

    final existing = await _repository.fetchBookings();
    final booking = Booking(
      id: 'bk_${DateTime.now().microsecondsSinceEpoch}',
      serviceId: serviceId,
      customerName: customerName.trim(),
      scheduledAt: scheduledAt,
      status: BookingStatus.confirmed,
      notes: notes.trim(),
    );

    final updated = <Booking>[...existing, booking];
    await _repository.saveBookings(updated);
    return booking;
  }

  Future<List<Booking>> cancelBooking(String bookingId) async {
    final existing = await _repository.fetchBookings();
    final updated = existing.map((Booking booking) {
      if (booking.id == bookingId) {
        return booking.copyWith(status: BookingStatus.cancelled);
      }
      return booking;
    }).toList();

    await _repository.saveBookings(updated);
    return updated;
  }
}
