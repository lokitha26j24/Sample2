import '../models/user_account.dart';
import '../repositories/user_repository.dart';
import '../storage/session_storage.dart';
import '../utils/password_hasher.dart';

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthenticationService {
  AuthenticationService(this._userRepository, {SessionStorage? sessionStorage})
    : _sessionStorage = sessionStorage ?? InMemorySessionStorage();

  final UserRepository _userRepository;
  final SessionStorage _sessionStorage;
  UserAccount? _currentUser;

  UserAccount? get currentUser => _currentUser;

  Future<UserAccount> register({
    required String fullName,
    required String username,
    required String email,
    required String phone,
    required String password,
  }) async {
    final trimmedName = fullName.trim();
    final trimmedUsername = username.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedPhone = phone.trim();

    if (trimmedName.isEmpty ||
        trimmedUsername.isEmpty ||
        normalizedEmail.isEmpty ||
        trimmedPhone.isEmpty ||
        password.isEmpty) {
      throw const AuthException('All registration fields are required.');
    }

    final existingByUsername = await _userRepository.findByUsername(
      trimmedUsername,
    );
    if (existingByUsername != null) {
      throw const AuthException('Username is already taken.');
    }

    final existingByEmail = await _userRepository.findByEmail(normalizedEmail);
    if (existingByEmail != null) {
      throw const AuthException('Email address is already registered.');
    }

    final salt = PasswordHasher.generateSalt();
    final passwordHash = PasswordHasher.hashPassword(password, salt);

    final newUser = UserAccount(
      id: 'usr_${DateTime.now().microsecondsSinceEpoch}',
      fullName: trimmedName,
      username: trimmedUsername,
      email: normalizedEmail,
      phone: trimmedPhone,
      passwordSalt: salt,
      passwordHash: passwordHash,
      createdAt: DateTime.now().toUtc(),
    );

    try {
      await _userRepository.createUser(newUser);
    } on DuplicateUserException catch (error) {
      throw AuthException(error.message);
    }

    await _startSession(newUser);
    return newUser;
  }

  Future<UserAccount> login({
    required String username,
    required String password,
  }) async {
    final normalizedUsername = username.trim();
    if (normalizedUsername.isEmpty || password.isEmpty) {
      throw const AuthException('Username and password are required.');
    }

    final user = await _userRepository.findByUsername(normalizedUsername);
    if (user == null) {
      throw const AuthException('Invalid username or password.');
    }

    final isValid = PasswordHasher.verifyPassword(
      password: password,
      salt: user.passwordSalt,
      expectedHash: user.passwordHash,
    );
    if (!isValid) {
      throw const AuthException('Invalid username or password.');
    }

    await _startSession(user);
    return user;
  }

  Future<UserAccount?> restoreSession() async {
    final session = await _sessionStorage.readSession();
    if (session == null || session.token.isEmpty) {
      _currentUser = null;
      return null;
    }

    final user = await _userRepository.findById(session.userId);
    if (user == null) {
      await _sessionStorage.clearSession();
      _currentUser = null;
      return null;
    }

    _currentUser = user;
    return user;
  }

  Future<UserAccount> updateProfile({
    required String fullName,
    required String email,
    required String phone,
  }) async {
    final current = _currentUser;
    if (current == null) {
      throw const AuthException('No active user session found.');
    }

    final trimmedName = fullName.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedPhone = phone.trim();

    if (trimmedName.isEmpty ||
        normalizedEmail.isEmpty ||
        trimmedPhone.isEmpty) {
      throw const AuthException('Full name, email, and phone are required.');
    }

    final existingByEmail = await _userRepository.findByEmail(normalizedEmail);
    if (existingByEmail != null && existingByEmail.id != current.id) {
      throw const AuthException('Email address is already registered.');
    }

    final updated = current.copyWith(
      fullName: trimmedName,
      email: normalizedEmail,
      phone: trimmedPhone,
    );

    try {
      await _userRepository.updateUser(updated);
    } on DuplicateUserException catch (error) {
      throw AuthException(error.message);
    }

    _currentUser = updated;
    return updated;
  }

  Future<void> logout() async {
    _currentUser = null;
    await _sessionStorage.clearSession();
  }

  Future<void> _startSession(UserAccount user) async {
    final token = PasswordHasher.generateSalt();
    await _sessionStorage.saveSession(userId: user.id, token: token);
    _currentUser = user;
  }
}
