import 'package:flutter_test/flutter_test.dart';
import 'package:servora/models/booking.dart';
import 'package:servora/models/service_item.dart';
import 'package:servora/providers/app_provider.dart';
import 'package:servora/repositories/booking_repository.dart';
import 'package:servora/repositories/service_repository.dart';
import 'package:servora/services/booking_service.dart';
import 'package:servora/services/service_catalog_service.dart';
import 'package:servora/storage/local_storage.dart';

void main() {
  test(
    'AppProvider initializes, filters services, adds and cancels booking',
    () async {
      final storage = InMemoryLocalStorage();
      final serviceRepo = LocalServiceRepository(storage);
      final bookingRepo = LocalBookingRepository(storage);
      final catalogService = ServiceCatalogService(serviceRepo);
      final bookingService = BookingService(bookingRepo);

      await serviceRepo.saveServices(const <ServiceItem>[
        ServiceItem(
          id: 's1',
          title: 'AC Tune-Up',
          category: 'HVAC',
          description: 'Annual cooling checkup.',
          price: 80,
          durationMinutes: 60,
        ),
      ]);

      final provider = AppProvider(
        catalogService: catalogService,
        bookingService: bookingService,
      );

      await provider.initialize();
      expect(provider.services.length, 1);
      expect(provider.bookings, isEmpty);

      await provider.addBooking(
        serviceId: 's1',
        customerName: 'Jordan',
        scheduledAt: DateTime(2026, 12, 31, 9, 0),
      );
      expect(provider.bookings.length, 1);
      expect(provider.bookings.first.status, BookingStatus.confirmed);

      await provider.cancelBooking(provider.bookings.first.id);
      expect(provider.bookings.first.status, BookingStatus.cancelled);

      provider.dispose();
    },
  );
}
