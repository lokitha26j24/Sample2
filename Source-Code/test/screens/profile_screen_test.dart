import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/providers/app_provider.dart';
import 'package:servora/providers/app_scope.dart';
import 'package:servora/repositories/booking_repository.dart';
import 'package:servora/repositories/service_repository.dart';
import 'package:servora/repositories/user_repository.dart';
import 'package:servora/screens/profile_screen.dart';
import 'package:servora/screens/welcome_screen.dart';
import 'package:servora/services/authentication_service.dart';
import 'package:servora/services/booking_service.dart';
import 'package:servora/services/service_catalog_service.dart';
import 'package:servora/storage/local_storage.dart';
import 'package:servora/theme/app_theme.dart';

void main() {
  Future<AppProvider> createAuthenticatedProvider() async {
    final storage = InMemoryLocalStorage();
    final authService = AuthenticationService(InMemoryUserRepository());
    await authService.register(
      fullName: 'Alex Citizen',
      username: 'alex_citizen',
      email: 'alex@example.com',
      phone: '5551234567',
      password: 'StrongPassword1!',
    );
    return AppProvider(
      catalogService: ServiceCatalogService(LocalServiceRepository(storage)),
      bookingService: BookingService(LocalBookingRepository(storage)),
      authService: authService,
    );
  }

  testWidgets(
    'ProfileScreen displays user info, updates profile, and logs out',
    (WidgetTester tester) async {
      final provider = await createAuthenticatedProvider();

      await tester.pumpWidget(
        AppScope(
          provider: provider,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ProfileScreen(),
          ),
        ),
      );

      expect(find.text('Alex Citizen'), findsAtLeastNWidgets(1));
      expect(find.text('@alex_citizen'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Alex Updated',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Phone'),
        '5559876543',
      );
      final saveButton = find.text('Save Changes');
      await tester.ensureVisible(saveButton);
      await tester.pumpAndSettle();
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      expect(find.text('Profile updated successfully.'), findsOneWidget);
      expect(provider.authService.currentUser?.fullName, 'Alex Updated');
      expect(provider.authService.currentUser?.phone, '5559876543');

      final logoutButton = find.text('Logout');
      await tester.ensureVisible(logoutButton);
      await tester.pumpAndSettle();
      await tester.tap(logoutButton);
      await tester.pumpAndSettle();

      expect(provider.authService.currentUser, isNull);
      expect(find.byType(WelcomeScreen), findsOneWidget);
    },
  );
}
