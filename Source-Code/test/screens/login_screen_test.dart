import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/providers/app_provider.dart';
import 'package:servora/providers/app_scope.dart';
import 'package:servora/repositories/booking_repository.dart';
import 'package:servora/repositories/service_repository.dart';
import 'package:servora/screens/forgot_password_screen.dart';
import 'package:servora/screens/home_screen.dart';
import 'package:servora/screens/login_screen.dart';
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
    );

    return AppScope(
      provider: provider,
      child: MaterialApp(theme: AppTheme.lightTheme, home: const LoginScreen()),
    );
  }

  testWidgets('LoginScreen shows validation errors on empty submit', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Username is required.'), findsOneWidget);
    expect(find.text('Password is required.'), findsOneWidget);
    expect(
      find.text('Please enter a valid username and password.'),
      findsOneWidget,
    );
  });

  testWidgets('LoginScreen navigates to ForgotPasswordScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    expect(find.text('Reset your password'), findsOneWidget);
  });

  testWidgets('LoginScreen shows error on invalid credentials', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(buildTestApp());

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'unknown_user',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'WrongPass1!',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Invalid username or password.'), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);
  });

  testWidgets('LoginScreen navigates to HomeScreen on valid login', (
    WidgetTester tester,
  ) async {
    final storage = InMemoryLocalStorage();
    final provider = AppProvider(
      catalogService: ServiceCatalogService(LocalServiceRepository(storage)),
      bookingService: BookingService(LocalBookingRepository(storage)),
    );
    await provider.authService.register(
      fullName: 'Alex Citizen',
      username: 'alex_citizen',
      email: 'alex@example.com',
      phone: '5551234567',
      password: 'StrongPass1!',
    );

    await tester.pumpWidget(
      AppScope(
        provider: provider,
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const LoginScreen(),
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Username'),
      'alex_citizen',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'StrongPass1!',
    );
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
