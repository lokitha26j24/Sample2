import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/models/service_application.dart';
import 'package:servora/repositories/application_repository.dart';
import 'package:servora/screens/application_history_screen.dart';
import 'package:servora/theme/app_theme.dart';

void main() {
  testWidgets('ApplicationHistoryScreen shows empty state when no records', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: ApplicationHistoryScreen(
          repository: InMemoryApplicationRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No Applications Yet'), findsOneWidget);
  });

  testWidgets('ApplicationHistoryScreen displays submitted applications', (
    WidgetTester tester,
  ) async {
    final repo = InMemoryApplicationRepository();
    await repo.saveApplication(
      ServiceApplication(
        id: 'SRV-20261228-654321',
        serviceId: 'gov_pan',
        serviceTitle: 'PAN Card Services',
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
        home: ApplicationHistoryScreen(repository: repo),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('PAN Card Services'), findsOneWidget);
    expect(find.text('Reference: SRV-20261228-654321'), findsOneWidget);
    expect(find.text('Submitted: 2026-12-28'), findsOneWidget);
    expect(find.text('SUBMITTED'), findsOneWidget);
  });
}
