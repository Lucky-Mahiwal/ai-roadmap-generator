import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

/// Manages all authentication operations with local SharedPreferences storage.
/// Passwords are stored only as SHA-256 hashes — never in plaintext.
class AuthService {
  static const _keyUsers = 'skillpath_users';
  static const _keyLoggedInUserId = 'skillpath_logged_in_uid';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  static SharedPreferences get _p {
    if (_prefs == null) throw StateError('AuthService.init() not called');
    return _prefs!;
  }

  // ── Hashing ──────────────────────────────────────────────────────────────

  static String _hash(String password) =>
      sha256.convert(utf8.encode(password)).toString();

  // ── User store helpers ────────────────────────────────────────────────────

  static List<AppUser> _loadAllUsers() {
    final raw = _p.getStringList(_keyUsers) ?? [];
    return raw.map((s) => AppUser.fromJson(s)).toList();
  }

  static Future<void> _saveAllUsers(List<AppUser> users) async {
    await _p.setStringList(_keyUsers, users.map((u) => u.toJson()).toList());
  }

  // ── Public API ────────────────────────────────────────────────────────────

  /// Register a new user. Returns the created [AppUser] on success,
  /// or throws a descriptive [AuthException].
  static Future<AppUser> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    final users = _loadAllUsers();

    if (users.any((u) => u.email == trimmedEmail)) {
      throw AuthException('An account with that email already exists.');
    }

    final newUser = AppUser(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      email: trimmedEmail,
      passwordHash: _hash(password),
      createdAt: DateTime.now(),
    );

    users.add(newUser);
    await _saveAllUsers(users);
    await _p.setString(_keyLoggedInUserId, newUser.id);
    return newUser;
  }

  /// Login with email/password. Returns the [AppUser] on success,
  /// or throws an [AuthException] on bad credentials.
  static Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim().toLowerCase();
    final users = _loadAllUsers();

    final user = users.where((u) => u.email == trimmedEmail).firstOrNull;
    if (user == null) {
      throw AuthException('No account found for that email address.');
    }
    if (user.passwordHash != _hash(password)) {
      throw AuthException('Incorrect password. Please try again.');
    }

    await _p.setString(_keyLoggedInUserId, user.id);
    return user;
  }

  /// Returns the currently logged-in [AppUser], or null if not authenticated.
  static AppUser? currentUser() {
    final uid = _p.getString(_keyLoggedInUserId);
    if (uid == null) return null;
    final users = _loadAllUsers();
    return users.where((u) => u.id == uid).firstOrNull;
  }

  /// Update display name for the logged-in user.
  static Future<AppUser> updateName(String newName) async {
    final uid = _p.getString(_keyLoggedInUserId);
    if (uid == null) throw AuthException('Not logged in.');
    final users = _loadAllUsers();
    final idx = users.indexWhere((u) => u.id == uid);
    if (idx == -1) throw AuthException('User not found.');
    final updated = users[idx].copyWith(name: newName.trim());
    users[idx] = updated;
    await _saveAllUsers(users);
    return updated;
  }

  /// Change password after verifying the old one.
  static Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final uid = _p.getString(_keyLoggedInUserId);
    if (uid == null) throw AuthException('Not logged in.');
    final users = _loadAllUsers();
    final idx = users.indexWhere((u) => u.id == uid);
    if (idx == -1) throw AuthException('User not found.');
    if (users[idx].passwordHash != _hash(currentPassword)) {
      throw AuthException('Current password is incorrect.');
    }
    final updated = AppUser(
      id: users[idx].id,
      name: users[idx].name,
      email: users[idx].email,
      passwordHash: _hash(newPassword),
      createdAt: users[idx].createdAt,
    );
    users[idx] = updated;
    await _saveAllUsers(users);
  }

  /// Log out the current user.
  static Future<void> logout() async {
    await _p.remove(_keyLoggedInUserId);
  }

  /// Delete the current account and all its data.
  static Future<void> deleteAccount() async {
    final uid = _p.getString(_keyLoggedInUserId);
    if (uid == null) return;
    final users = _loadAllUsers();
    users.removeWhere((u) => u.id == uid);
    await _saveAllUsers(users);
    await _p.remove(_keyLoggedInUserId);
  }
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
  @override
  String toString() => message;
}
