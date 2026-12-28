import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/data/default_services.dart';
import 'package:servora/providers/app_provider.dart';
import 'package:servora/providers/app_scope.dart';
import 'package:servora/repositories/booking_repository.dart';
import 'package:servora/repositories/service_repository.dart';
import 'package:servora/repositories/user_repository.dart';
import 'package:servora/screens/home_screen.dart';
import 'package:servora/screens/welcome_screen.dart';
import 'package:servora/services/authentication_service.dart';
import 'package:servora/services/booking_service.dart';
import 'package:servora/services/service_catalog_service.dart';
import 'package:servora/storage/local_storage.dart';
import 'package:servora/storage/session_storage.dart';
import 'package:servora/theme/app_theme.dart';

void main() {
  Future<({AppProvider provider, InMemorySessionStorage sessionStorage})>
  createLoadedProvider() async {
    final storage = InMemoryLocalStorage();
    final sessionStorage = InMemorySessionStorage();
    final serviceRepo = LocalServiceRepository(storage);
    await serviceRepo.saveServices(DefaultServices.items);

    final authService = AuthenticationService(
      InMemoryUserRepository(),
      sessionStorage: sessionStorage,
    );
    await authService.register(
      fullName: 'Alex Citizen',
      username: 'alex_citizen',
      email: 'alex@example.com',
      phone: '5551234567',
      password: 'StrongPassword1!',
    );

    final provider = AppProvider(
      catalogService: ServiceCatalogService(serviceRepo),
      bookingService: BookingService(LocalBookingRepository(storage)),
      authService: authService,
    );
    await provider.initialize();
    return (provider: provider, sessionStorage: sessionStorage);
  }

  testWidgets(
    'HomeScreen displays personalized welcome, actions, and filters',
    (WidgetTester tester) async {
      final setup = await createLoadedProvider();

      await tester.pumpWidget(
        AppScope(
          provider: setup.provider,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HomeScreen(),
          ),
        ),
      );

      expect(find.text('Welcome back, Alex'), findsOneWidget);
      expect(find.text('Quick Actions'), findsOneWidget);
      expect(find.text('Book Service'), findsOneWidget);
      expect(find.text('Aadhaar Card Services'), findsOneWidget);

      final publicChip = find.widgetWithText(ChoiceChip, 'Public Services');
      await tester.ensureVisible(publicChip);
      await tester.pumpAndSettle();
      await tester.tap(publicChip);
      await tester.pumpAndSettle();

      expect(find.text('Civic Issue Report'), findsOneWidget);
      expect(find.text('Aadhaar Card Services'), findsNothing);
    },
  );

  testWidgets(
    'HomeScreen logout clears session and navigates to WelcomeScreen',
    (WidgetTester tester) async {
      final setup = await createLoadedProvider();

      await tester.pumpWidget(
        AppScope(
          provider: setup.provider,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HomeScreen(),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Logout'));
      await tester.pumpAndSettle();

      expect(setup.provider.authService.currentUser, isNull);
      expect(await setup.sessionStorage.readSession(), isNull);
      expect(find.byType(WelcomeScreen), findsOneWidget);
    },
  );
}
