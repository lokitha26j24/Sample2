import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/providers/app_provider.dart';
import 'package:servora/providers/app_scope.dart';
import 'package:servora/repositories/booking_repository.dart';
import 'package:servora/repositories/service_repository.dart';
import 'package:servora/repositories/user_repository.dart';
import 'package:servora/screens/register_screen.dart';
import 'package:servora/services/authentication_service.dart';
import 'package:servora/services/booking_service.dart';
import 'package:servora/services/service_catalog_service.dart';
import 'package:servora/storage/local_storage.dart';
import 'package:servora/theme/app_theme.dart';

void main() {
  Widget buildTestApp() {
    final storage = InMemoryLocalStorage();
    final provider = AppProvider(
      catalogService: ServiceCatalogService(LocalServiceRepository(storage)),
      bookingService: BookingService(LocalBookingRepository(storage)),
      authService: AuthenticationService(InMemoryUserRepository()),
    );

    return AppScope(
      provider: provider,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: const RegisterScreen(),
      ),
    );
  }

  testWidgets('RegisterScreen shows validation errors for empty submit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    await tester.ensureVisible(find.text('Create Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Full name is required.'), findsOneWidget);
    expect(find.text('Username is required.'), findsOneWidget);
    expect(find.text('Email is required.'), findsOneWidget);
    expect(find.text('Phone number is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
    expect(find.text('Please confirm your password.'), findsOneWidget);
    expect(
      find.text('Please fix the highlighted errors and try again.'),
      findsOneWidget,
    );
  });

  testWidgets('RegisterScreen shows success message for valid form', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Full Name'),
      'Alex Citizen',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'alex_citizen',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'alex@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Phone'),
      '5551234567',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'StrongPass1!',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Confirm Password'),
      'StrongPass1!',
    );

    await tester.ensureVisible(find.text('Create Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(
      find.text('Account created successfully for Alex Citizen.'),
      findsOneWidget,
    );
  });

  testWidgets(
    'RegisterScreen toggles password and confirm password independently',
    (WidgetTester tester) async {
      await tester.pumpWidget(buildTestApp());

      expect(find.byTooltip('Show password'), findsNWidgets(2));
      expect(find.byTooltip('Hide password'), findsNothing);

      // Toggle only the first password field
      await tester.tap(find.byTooltip('Show password').first);
      await tester.pump();

      expect(find.byTooltip('Hide password'), findsOneWidget);
      expect(find.byTooltip('Show password'), findsOneWidget);

      // Toggle the confirm password field as well
      await tester.tap(find.byTooltip('Show password').first);
      await tester.pump();

      expect(find.byTooltip('Hide password'), findsNWidgets(2));
      expect(find.byTooltip('Show password'), findsNothing);
    },
  );
}
