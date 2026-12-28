import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/theme/app_colors.dart';
import 'package:servora/theme/app_theme.dart';
import 'package:servora/widgets/responsive_container.dart';

void main() {
  test('AppTheme uses Material 3 and government-services palette', () {
    final theme = AppTheme.lightTheme;

    expect(theme.useMaterial3, isTrue);
    expect(theme.colorScheme.primary, AppColors.primary);
    expect(theme.colorScheme.secondary, AppColors.secondary);
    expect(theme.scaffoldBackgroundColor, AppColors.background);
    expect(theme.appBarTheme.backgroundColor, AppColors.primary);
    expect(theme.appBarTheme.foregroundColor, Colors.white);
  });

  testWidgets('ResponsiveContainer constrains and renders child', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ResponsiveContainer(
            maxWidth: 800,
            child: Text('Citizen Services'),
          ),
        ),
      ),
    );

    expect(find.text('Citizen Services'), findsOneWidget);
    final constrainedBox = tester.widget<ConstrainedBox>(
      find
          .ancestor(
            of: find.text('Citizen Services'),
            matching: find.byType(ConstrainedBox),
          )
          .first,
    );
    expect(constrainedBox.constraints.maxWidth, 800);
  });
}
