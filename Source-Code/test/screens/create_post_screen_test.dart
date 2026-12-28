import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servora/providers/app_provider.dart';
import 'package:servora/providers/app_scope.dart';
import 'package:servora/repositories/booking_repository.dart';
import 'package:servora/repositories/community_repository.dart';
import 'package:servora/repositories/service_repository.dart';
import 'package:servora/repositories/user_repository.dart';
import 'package:servora/screens/create_post_screen.dart';
import 'package:servora/services/authentication_service.dart';
import 'package:servora/services/booking_service.dart';
import 'package:servora/services/service_catalog_service.dart';
import 'package:servora/storage/local_storage.dart';
import 'package:servora/theme/app_theme.dart';

void main() {
  testWidgets(
    'CreatePostScreen validates input and saves post linked to logged-in user',
    (WidgetTester tester) async {
      final storage = InMemoryLocalStorage();
      final authService = AuthenticationService(InMemoryUserRepository());
      final user = await authService.register(
        fullName: 'Alex Citizen',
        username: 'alex_citizen',
        email: 'alex@example.com',
        phone: '5551234567',
        password: 'StrongPassword1!',
      );
      final provider = AppProvider(
        catalogService: ServiceCatalogService(LocalServiceRepository(storage)),
        bookingService: BookingService(LocalBookingRepository(storage)),
        authService: authService,
      );
      final repo = InMemoryCommunityRepository();

      await tester.pumpWidget(
        AppScope(
          provider: provider,
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: CreatePostScreen(repository: repo),
          ),
        ),
      );

      final publishButton = find.text('Publish Post');
      await tester.ensureVisible(publishButton);
      await tester.pumpAndSettle();
      await tester.tap(publishButton);
      await tester.pumpAndSettle();

      expect(find.text('Title is required.'), findsOneWidget);
      expect(find.text('Description is required.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Title'),
        'Water supply maintenance',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Description'),
        'Scheduled maintenance tomorrow from 8 AM to 11 AM.',
      );

      await tester.ensureVisible(publishButton);
      await tester.pumpAndSettle();
      await tester.tap(publishButton);
      await tester.pumpAndSettle();

      final saved = await repo.fetchPosts();
      expect(saved.length, 1);
      expect(saved.first.title, 'Water supply maintenance');
      expect(saved.first.authorId, user.id);
      expect(saved.first.authorName, 'Alex Citizen');
    },
  );
}
