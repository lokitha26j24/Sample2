import 'package:flutter_test/flutter_test.dart';
import 'package:servora/utils/password_hasher.dart';

void main() {
  test('generateSalt produces unique non-empty hex salts', () {
    final saltA = PasswordHasher.generateSalt();
    final saltB = PasswordHasher.generateSalt();

    expect(saltA.length, 32);
    expect(saltB.length, 32);
    expect(saltA, isNot(equals(saltB)));
  });

  test('hashPassword produces different hashes for same password with different salts', () {
    const password = 'StrongPassword1!';
    final saltA = PasswordHasher.generateSalt();
    final saltB = PasswordHasher.generateSalt();

    final hashA = PasswordHasher.hashPassword(password, saltA);
    final hashB = PasswordHasher.hashPassword(password, saltB);

    expect(hashA, isNot(equals(password)));
    expect(hashA, isNot(equals(hashB)));
    expect(hashA.length, 64);
  });

  test(
    'verifyPassword validates matching and rejects mismatched passwords',
    () {
      const password = 'StrongPassword1!';
      final salt = PasswordHasher.generateSalt();
      final hash = PasswordHasher.hashPassword(password, salt);

      expect(
        PasswordHasher.verifyPassword(
          password: password,
          salt: salt,
          expectedHash: hash,
        ),
        isTrue,
      );
      expect(
        PasswordHasher.verifyPassword(
          password: 'WrongPassword!',
          salt: salt,
          expectedHash: hash,
        ),
        isFalse,
      );
      expect(
        PasswordHasher.verifyPassword(
          password: password,
          salt: PasswordHasher.generateSalt(),
          expectedHash: hash,
        ),
        isFalse,
      );
    },
  );
}
