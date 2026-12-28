import 'dart:convert';

import '../models/user_account.dart';
import '../storage/local_storage.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthenticationService {
  AuthenticationService(this._storage);

  static const String _usersKey = 'servora_users';

  final LocalStorage _storage;
  UserAccount? _currentUser;

  UserAccount? get currentUser => _currentUser;

  Future<UserAccount> register({
    required String fullName,
    required String username,
    required String email,
    required String phone,
    required String password,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    final normalizedEmail = email.trim().toLowerCase();

    if (fullName.trim().isEmpty ||
        normalizedUsername.isEmpty ||
        normalizedEmail.isEmpty ||
        phone.trim().isEmpty ||
        password.isEmpty) {
      throw const AuthException('All registration fields are required.');
    }

    final users = await _loadUsers();

    final duplicateUsername = users.any(
      (UserAccount user) => user.username.toLowerCase() == normalizedUsername,
    );
    if (duplicateUsername) {
      throw const AuthException('Username is already taken.');
    }

    final duplicateEmail = users.any(
      (UserAccount user) => user.email.toLowerCase() == normalizedEmail,
    );
    if (duplicateEmail) {
      throw const AuthException('Email address is already registered.');
    }

    final newUser = UserAccount(
      id: 'usr_${DateTime.now().microsecondsSinceEpoch}',
      fullName: fullName.trim(),
      username: username.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      passwordHash: _hashPassword(password),
    );

    users.add(newUser);
    await _saveUsers(users);
    _currentUser = newUser;
    return newUser;
  }

  Future<UserAccount> login({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = username.trim().toLowerCase();
    if (normalizedUsername.isEmpty || password.isEmpty) {
      throw const AuthException('Username and password are required.');
    }

    final users = await _loadUsers();
    final passwordHash = _hashPassword(password);

    for (final user in users) {
      if (user.username.toLowerCase() == normalizedUsername &&
          user.passwordHash == passwordHash) {
        _currentUser = user;
        return user;
      }
    }

    throw const AuthException('Invalid username or password.');
  }

  void logout() {
    _currentUser = null;
  }

  Future<List<UserAccount>> _loadUsers() async {
    final raw = await _storage.read(_usersKey);
    if (raw == null || raw.isEmpty) {
      return <UserAccount>[];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (dynamic item) => UserAccount.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> _saveUsers(List<UserAccount> users) async {
    final encoded = jsonEncode(
      users.map((UserAccount user) => user.toJson()).toList(),
    );
    await _storage.write(_usersKey, encoded);
  }

  /// Deterministic local digest for offline demo authentication.
  String _hashPassword(String password) {
    final bytes = utf8.encode('servora::$password');
    var hash = 0x811c9dc5;
    for (final byte in bytes) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0xffffffff;
    }
    return hash.toRadixString(16).padLeft(8, '0');
  }
}
