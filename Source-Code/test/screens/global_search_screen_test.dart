import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/screens/global_search_screen.dart';
import 'package:servora/screens/service_details_screen.dart';
import 'package:servora/theme/app_theme.dart';

void main() {
  testWidgets(
    'GlobalSearchScreen filters by name or category and opens details',
    (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          home: const GlobalSearchScreen(),
        ),
      );

      expect(find.text('Aadhaar Card Services'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'PAN');
      await tester.pumpAndSettle();

      expect(find.text('PAN Card Services'), findsOneWidget);
      expect(find.text('Aadhaar Card Services'), findsNothing);

      await tester.tap(find.text('PAN Card Services'));
      await tester.pumpAndSettle();

      expect(find.byType(ServiceDetailsScreen), findsOneWidget);
      expect(find.text('Apply Now'), findsOneWidget);
    },
  );
}
