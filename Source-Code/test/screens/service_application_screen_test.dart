import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/data/default_services.dart';
import 'package:servora/screens/application_confirmation_screen.dart';
import 'package:servora/screens/service_application_screen.dart';
import 'package:servora/services/application_submission_service.dart';
import 'package:servora/storage/local_storage.dart';
import 'package:servora/theme/app_theme.dart';

void main() {
  testWidgets(
    'ServiceApplicationScreen validates and navigates to confirmation screen',
    (WidgetTester tester) async {
      final submissionService = ApplicationSubmissionService(
        InMemoryLocalStorage(),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ServiceApplicationScreen(
            service: DefaultServices.items.first,
            submissionService: submissionService,
          ),
        ),
      );

      final submitBtn = find.text('Submit Application');
      await tester.ensureVisible(submitBtn);
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.text('Applicant name is required.'), findsOneWidget);
      expect(find.text('Email is required.'), findsOneWidget);
      expect(find.text('Phone number is required.'), findsOneWidget);
      expect(find.text('Address is required.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Applicant Full Name'),
        'Alex Citizen',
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
        find.widgetWithText(TextFormField, 'Residential Address'),
        '12 Civic Center Road',
      );

      await tester.ensureVisible(submitBtn);
      await tester.pumpAndSettle();
      await tester.tap(submitBtn);
      await tester.pumpAndSettle();

      expect(find.byType(ApplicationConfirmationScreen), findsOneWidget);
      expect(find.text('Reference Number'), findsOneWidget);
      expect(find.textContaining('SRV-'), findsOneWidget);
      expect(find.text('Back to Home'), findsOneWidget);
    },
  );
}
