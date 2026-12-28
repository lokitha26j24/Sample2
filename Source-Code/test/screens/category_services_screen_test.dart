import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/data/default_services.dart';
import 'package:servora/providers/app_provider.dart';
import 'package:servora/providers/app_scope.dart';
import 'package:servora/repositories/booking_repository.dart';
import 'package:servora/repositories/service_repository.dart';
import 'package:servora/screens/category_services_screen.dart';
import 'package:servora/screens/home_screen.dart';
import 'package:servora/services/booking_service.dart';
import 'package:servora/services/service_catalog_service.dart';
import 'package:servora/storage/local_storage.dart';
import 'package:servora/theme/app_theme.dart';
import 'package:servora/widgets/category_card.dart';

void main() {
  testWidgets('HomeScreen CategoryCard navigates to CategoryServicesScreen', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryLocalStorage();
    final serviceRepo = LocalServiceRepository(storage);
    await serviceRepo.saveServices(DefaultServices.items);

    final provider = AppProvider(
      catalogService: ServiceCatalogService(serviceRepo),
      bookingService: BookingService(LocalBookingRepository(storage)),
    );
    await provider.initialize();

    await tester.pumpWidget(
      AppScope(
        provider: provider,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const HomeScreen(),
        ),
      ),
    );

    final welfareCard = find.widgetWithText(CategoryCard, 'Welfare Schemes');
    expect(welfareCard, findsOneWidget);
    await tester.ensureVisible(welfareCard);
    await tester.pumpAndSettle();
    await tester.tap(welfareCard);
    await tester.pumpAndSettle();

    expect(find.byType(CategoryServicesScreen), findsOneWidget);
    expect(find.text('Housing Support Scheme'), findsOneWidget);
    expect(find.text('Student Grant Application'), findsOneWidget);
    expect(find.text('Aadhaar Card Services'), findsNothing);
  });
}
