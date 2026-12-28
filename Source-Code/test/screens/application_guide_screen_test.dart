import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/data/default_services.dart';
import 'package:servora/screens/application_guide_screen.dart';
import 'package:servora/screens/service_application_screen.dart';
import 'package:servora/theme/app_theme.dart';

void main() {
  testWidgets(
    'ApplicationGuideScreen shows eligibility, documents, and instructions',
    (WidgetTester tester) async {
      final service = DefaultServices.items.first;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: ApplicationGuideScreen(initialService: service),
        ),
      );

      expect(find.text('Step-by-Step Service Guide'), findsOneWidget);
      expect(find.text('Eligibility Requirements'), findsOneWidget);
      expect(find.text('Required Documents'), findsOneWidget);
      expect(find.text('Step-by-Step Instructions'), findsOneWidget);
      expect(find.text(service.title), findsOneWidget);

      final startButton = find.text('Start Application');
      await tester.ensureVisible(startButton);
      await tester.pumpAndSettle();
      await tester.tap(startButton);
      await tester.pumpAndSettle();

      expect(find.byType(ServiceApplicationScreen), findsOneWidget);
    },
  );
}
