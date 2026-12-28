import 'package:flutter_test/flutter_test.dart';
import 'package:servora/app.dart';
import 'package:servora/utils/app_constants.dart';

void main() {
  testWidgets('ServoraApp renders app name and tagline', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const ServoraApp());

    expect(find.text(AppConstants.appName), findsAtLeastNWidgets(1));
    expect(find.text(AppConstants.appTagline), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });
}
