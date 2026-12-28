import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

class PasswordHasher {
  PasswordHasher._();

  static const int _saltLengthBytes = 16;
  static const int _iterations = 10000;

  /// Generates a cryptographically secure random salt encoded as hex.
  static String generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(
      _saltLengthBytes,
      (_) => random.nextInt(256),
    );
    return bytes.map((int b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Derives a salted, iterated SHA-256 hash for [password] and [salt].
  static String hashPassword(String password, String salt) {
    final saltBytes = utf8.encode(salt);
    final passwordBytes = utf8.encode(password);

    var digest = sha256.convert(<int>[...saltBytes, ...passwordBytes]).bytes;
    for (var i = 1; i < _iterations; i++) {
      digest = sha256.convert(<int>[...digest, ...saltBytes]).bytes;
    }

    return digest.map((int b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// Verifies [password] against [expectedHash] and [salt] using a
  /// constant-time comparison.
  static bool verifyPassword({
    required String password,
    required String salt,
    required String expectedHash,
  }) {
    final actualHash = hashPassword(password, salt);
    if (actualHash.length != expectedHash.length) {
      return false;
    }

    var diff = 0;
    for (var i = 0; i < actualHash.length; i++) {
      diff |= actualHash.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }
}
