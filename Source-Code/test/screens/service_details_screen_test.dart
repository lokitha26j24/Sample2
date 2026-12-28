import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/data/default_services.dart';
import 'package:servora/screens/service_application_screen.dart';
import 'package:servora/screens/service_details_screen.dart';
import 'package:servora/theme/app_theme.dart';

void main() {
  testWidgets(
    'ServiceDetailsScreen displays details and navigates to application form',
    (WidgetTester tester) async {
      final service = DefaultServices.items.first;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ServiceDetailsScreen(service: service),
        ),
      );

      expect(find.text(service.title), findsAtLeastNWidgets(1));
      expect(find.text('Eligibility'), findsOneWidget);
      expect(find.text('Required Documents'), findsOneWidget);
      expect(find.text('Application Procedure'), findsOneWidget);
      expect(find.text('Official Website'), findsOneWidget);
      expect(find.text(service.officialUrl), findsOneWidget);

      final applyButton = find.text('Apply Now');
      await tester.ensureVisible(applyButton);
      await tester.pumpAndSettle();
      await tester.tap(applyButton);
      await tester.pumpAndSettle();

      expect(find.byType(ServiceApplicationScreen), findsOneWidget);
      expect(find.text('Submit Application'), findsOneWidget);
    },
  );
}
