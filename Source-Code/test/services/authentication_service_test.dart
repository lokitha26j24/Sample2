import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:servora/repositories/user_repository.dart';
import 'package:servora/services/authentication_service.dart';
import 'package:servora/storage/app_database.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
  });

  late InMemoryUserRepository userRepository;
  late AuthenticationService authService;

  setUp(() {
    userRepository = InMemoryUserRepository();
    authService = AuthenticationService(userRepository);
  });

  test('register creates user with salted hash and login succeeds', () async {
    const rawPassword = 'StrongPassword1!';
    final user = await authService.register(
      fullName: 'Alex Citizen',
      username: 'alex_citizen',
      email: 'alex@example.com',
      phone: '5551234567',
      password: rawPassword,
    );

    expect(user.username, 'alex_citizen');
    expect(user.passwordSalt, isNotEmpty);
    expect(user.passwordHash, isNot(equals(rawPassword)));
    expect(authService.currentUser?.id, user.id);

    await authService.logout();
    expect(authService.currentUser, isNull);

    final loggedIn = await authService.login(
      username: 'ALEX_CITIZEN',
      password: rawPassword,
    );
    expect(loggedIn.id, user.id);
    expect(authService.currentUser?.id, user.id);
  });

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

  test(
    'registered account remains available after simulated app restart',
    () async {
      final tempDir = await Directory.systemTemp.createTemp(
        'servora_auth_test_',
      );
      final dbPath = p.join(tempDir.path, 'auth_restart.db');

      try {
        // Session 1: register user and close database.
        final dbSession1 = AppDatabase(
          databasePath: dbPath,
          databaseFactory: databaseFactoryFfi,
        );
        final authSession1 = AuthenticationService(
          SqliteUserRepository(dbSession1),
        );

        final registered = await authSession1.register(
          fullName: 'Jordan Public',
          username: 'jordan_pub',
          email: 'jordan@example.com',
          phone: '5552223333',
          password: 'SafePassword9!',
        );
        await dbSession1.close();

        // Session 2: reopen fresh database/service instances and verify login.
        final dbSession2 = AppDatabase(
          databasePath: dbPath,
          databaseFactory: databaseFactoryFfi,
        );
        final authSession2 = AuthenticationService(
          SqliteUserRepository(dbSession2),
        );

        final loggedIn = await authSession2.login(
          username: 'jordan_pub',
          password: 'SafePassword9!',
        );
        expect(loggedIn.id, registered.id);
        expect(loggedIn.email, 'jordan@example.com');

        await dbSession2.close();
      } finally {
        if (await tempDir.exists()) {
          await tempDir.delete(recursive: true);
        }
      }
    },
  );
}
