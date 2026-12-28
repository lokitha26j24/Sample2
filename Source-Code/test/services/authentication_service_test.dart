import 'package:flutter_test/flutter_test.dart';
import 'package:servora/services/authentication_service.dart';
import 'package:servora/storage/local_storage.dart';

void main() {
  late InMemoryLocalStorage storage;
  late AuthenticationService authService;

  setUp(() {
    storage = InMemoryLocalStorage();
    authService = AuthenticationService(storage);
  });

  test(
    'register creates user and login succeeds with valid credentials',
    () async {
      final user = await authService.register(
        fullName: 'Alex Citizen',
        username: 'alex_citizen',
        email: 'alex@example.com',
        phone: '5551234567',
        password: 'StrongPassword1!',
      );

      expect(user.username, 'alex_citizen');
      expect(authService.currentUser?.id, user.id);

      authService.logout();
      expect(authService.currentUser, isNull);

      final loggedIn = await authService.login(
        username: 'ALEX_CITIZEN',
        password: 'StrongPassword1!',
      );
      expect(loggedIn.id, user.id);
      expect(authService.currentUser?.id, user.id);
    },
  );

  test('register rejects duplicate username and duplicate email', () async {
    await authService.register(
      fullName: 'Alex Citizen',
      username: 'alex_citizen',
      email: 'alex@example.com',
      phone: '5551234567',
      password: 'StrongPassword1!',
    );

    await expectLater(
      () => authService.register(
        fullName: 'Another User',
        username: 'alex_citizen',
        email: 'other@example.com',
        phone: '5559876543',
        password: 'StrongPassword1!',
      ),
      throwsA(isA<AuthException>()),
    );

    await expectLater(
      () => authService.register(
        fullName: 'Another User',
        username: 'other_user',
        email: 'ALEX@example.com',
        phone: '5559876543',
        password: 'StrongPassword1!',
      ),
      throwsA(isA<AuthException>()),
    );
  });

  test('login throws AuthException for invalid credentials', () async {
    await expectLater(
      () => authService.login(username: 'nobody', password: 'WrongPassword1!'),
      throwsA(isA<AuthException>()),
    );
  });
}
