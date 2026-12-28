import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/screens/login_screen.dart';
import 'package:servora/screens/register_screen.dart';
import 'package:servora/screens/welcome_screen.dart';
import 'package:servora/theme/app_theme.dart';
import 'package:servora/utils/app_constants.dart';

void main() {
  testWidgets('WelcomeScreen navigates to LoginScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const WelcomeScreen()),
    );

    expect(find.text('Welcome to ${AppConstants.appName}'), findsOneWidget);
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.text('Sign in to ${AppConstants.appName}'), findsOneWidget);
  });

  testWidgets('WelcomeScreen navigates to RegisterScreen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.lightTheme, home: const WelcomeScreen()),
    );

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.byType(RegisterScreen), findsOneWidget);
    expect(
      find.text('Create your ${AppConstants.appName} account'),
      findsOneWidget,
    );
  });
}
