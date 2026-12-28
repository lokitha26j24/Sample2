import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/models/service_application.dart';
import 'package:servora/repositories/application_repository.dart';
import 'package:servora/screens/application_tracking_screen.dart';
import 'package:servora/theme/app_theme.dart';

void main() {
  testWidgets(
    'ApplicationTrackingScreen shows demo notice, not-found, and found details',
    (WidgetTester tester) async {
      final repo = InMemoryApplicationRepository();
      await repo.saveApplication(
        ServiceApplication(
          id: 'SRV-20261228-123456',
          serviceId: 'gov_aadhaar',
          serviceTitle: 'Aadhaar Card Services',
          category: 'Identity Services',
          applicantName: 'Alex Citizen',
          email: 'alex@example.com',
          phone: '5551234567',
          address: '12 Civic Road',
          status: ApplicationStatus.submitted,
          submittedAt: DateTime.utc(2026, 12, 28),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ApplicationTrackingScreen(repository: repo),
        ),
      );

      expect(
        find.textContaining('Local demo information only'),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Reference Number'),
        'SRV-00000000-000000',
      );
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Track Application'),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('No application found for that reference number.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Reference Number'),
        'SRV-20261228-123456',
      );
      await tester.tap(
        find.widgetWithText(ElevatedButton, 'Track Application'),
      );
      await tester.pumpAndSettle();

      expect(find.text('Aadhaar Card Services'), findsOneWidget);
      expect(
        find.text('Reference Number: SRV-20261228-123456'),
        findsOneWidget,
      );
      expect(find.text('Submission Date: 2026-12-28'), findsOneWidget);
      expect(find.text('SUBMITTED'), findsOneWidget);
    },
  );
}
