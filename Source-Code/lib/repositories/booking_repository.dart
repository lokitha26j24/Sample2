import 'dart:convert';

import '../models/booking.dart';
import '../storage/local_storage.dart';

abstract class BookingRepository {
  Future<List<Booking>> fetchBookings();
  Future<void> saveBookings(List<Booking> bookings);
}

class LocalBookingRepository implements BookingRepository {
  LocalBookingRepository(this._storage);

  static const String _storageKey = 'servora_bookings';

  final LocalStorage _storage;

  @override
  Future<List<Booking>> fetchBookings() async {
    final raw = await _storage.read(_storageKey);
    if (raw == null || raw.isEmpty) {
      return <Booking>[];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((dynamic item) => Booking.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveBookings(List<Booking> bookings) async {
    final encoded = jsonEncode(
      bookings.map((Booking item) => item.toJson()).toList(),
    );
    await _storage.write(_storageKey, encoded);
  }
}
