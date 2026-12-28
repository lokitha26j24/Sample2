import 'package:flutter_test/flutter_test.dart';
import 'package:servora/app.dart';
import 'package:servora/providers/app_provider.dart';
import 'package:servora/repositories/booking_repository.dart';
import 'package:servora/repositories/service_repository.dart';
import 'package:servora/repositories/user_repository.dart';
import 'package:servora/services/authentication_service.dart';
import 'package:servora/services/booking_service.dart';
import 'package:servora/services/service_catalog_service.dart';
import 'package:servora/storage/local_storage.dart';
import 'package:servora/storage/session_storage.dart';
import 'package:servora/utils/app_constants.dart';

void main() {
  testWidgets('ServoraApp renders app name and tagline', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryLocalStorage();
    final provider = AppProvider(
      catalogService: ServiceCatalogService(LocalServiceRepository(storage)),
      bookingService: BookingService(LocalBookingRepository(storage)),
      authService: AuthenticationService(
        InMemoryUserRepository(),
        sessionStorage: InMemorySessionStorage(),
      ),
    );

    await tester.pumpWidget(ServoraApp(provider: provider));

    expect(find.text(AppConstants.appName), findsAtLeastNWidgets(1));
    expect(find.text(AppConstants.appTagline), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });
}
