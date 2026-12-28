import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
  testWidgets(
    'HomeScreen logout clears session and navigates to WelcomeScreen',
    (WidgetTester tester) async {
      final storage = InMemoryLocalStorage();
      final sessionStorage = InMemorySessionStorage();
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
        catalogService: ServiceCatalogService(LocalServiceRepository(storage)),
        bookingService: BookingService(LocalBookingRepository(storage)),
        authService: authService,
      );

      expect(authService.currentUser, isNotNull);
      expect(await sessionStorage.readSession(), isNotNull);

      await tester.pumpWidget(
        AppScope(
          provider: provider,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const HomeScreen(),
          ),
        ),
      );

      await tester.tap(find.byTooltip('Logout'));
      await tester.pumpAndSettle();

      expect(authService.currentUser, isNull);
      expect(await sessionStorage.readSession(), isNull);
      expect(find.byType(WelcomeScreen), findsOneWidget);
    },
  );
}
