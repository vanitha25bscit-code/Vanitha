import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Represents a registered local learner account on this device.
@immutable
class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.isGuest = false,
  });

  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final bool isGuest;

  String get firstName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Learner';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  String get initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'CL';
    if (parts.length == 1) {
      return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  AuthUser copyWith({
    String? name,
    String? email,
    String? passwordHash,
    bool? isGuest,
  }) {
    return AuthUser(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      isGuest: isGuest ?? this.isGuest,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'isGuest': isGuest,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: (json['id'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Learner',
      email: (json['email'] as String?) ?? '',
      passwordHash: (json['passwordHash'] as String?) ?? '',
      isGuest: (json['isGuest'] as bool?) ?? false,
    );
  }
}

@immutable
class AuthSnapshot {
  const AuthSnapshot({
    this.users = const <AuthUser>[],
    this.activeUserId,
    this.isGuestSession = false,
    this.guestName = 'Guest Learner',
  });

  final List<AuthUser> users;
  final String? activeUserId;
  final bool isGuestSession;
  final String guestName;

  static const storageKey = 'calloralang_auth_v1';

  factory AuthSnapshot.empty() => const AuthSnapshot();

  Map<String, dynamic> toJson() => {
        'users': users.map((user) => user.toJson()).toList(),
        'activeUserId': activeUserId,
        'isGuestSession': isGuestSession,
        'guestName': guestName,
      };

  factory AuthSnapshot.fromJson(Map<String, dynamic> json) {
    final rawUsers = json['users'];
    final users = <AuthUser>[];
    if (rawUsers is List) {
      for (final item in rawUsers) {
        if (item is Map<String, dynamic>) {
          users.add(AuthUser.fromJson(item));
        } else if (item is Map) {
          users.add(AuthUser.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    final rawGuestName = json['guestName'];
    final guestName = rawGuestName is String && rawGuestName.trim().isNotEmpty
        ? rawGuestName.trim()
        : 'Guest Learner';
    return AuthSnapshot(
      users: List<AuthUser>.unmodifiable(users),
      activeUserId: json['activeUserId'] as String?,
      isGuestSession: (json['isGuestSession'] as bool?) ?? false,
      guestName: guestName,
    );
  }
}

abstract interface class AuthStore {
  Future<AuthSnapshot> load();
  Future<void> save(AuthSnapshot snapshot);
}

class InMemoryAuthStore implements AuthStore {
  InMemoryAuthStore([AuthSnapshot? initial])
      : _snapshot = initial ?? AuthSnapshot.empty();

  AuthSnapshot _snapshot;

  @override
  Future<AuthSnapshot> load() async => _snapshot;

  @override
  Future<void> save(AuthSnapshot snapshot) async {
    _snapshot = snapshot;
  }
}

class SharedPreferencesAuthStore implements AuthStore {
  SharedPreferencesAuthStore({
    this._preferences,
    this.key = AuthSnapshot.storageKey,
  });

  final SharedPreferences? _preferences;
  final String key;

  @override
  Future<AuthSnapshot> load() async {
    final prefs = _preferences ?? await SharedPreferences.getInstance();
    final encoded = prefs.getString(key);
    if (encoded == null || encoded.isEmpty) return AuthSnapshot.empty();
    try {
      final decoded = jsonDecode(encoded);
      if (decoded is Map<String, dynamic>) {
        return AuthSnapshot.fromJson(decoded);
      }
      if (decoded is Map) {
        return AuthSnapshot.fromJson(Map<String, dynamic>.from(decoded));
      }
    } on FormatException {
      return AuthSnapshot.empty();
    } on TypeError {
      return AuthSnapshot.empty();
    }
    return AuthSnapshot.empty();
  }

  @override
  Future<void> save(AuthSnapshot snapshot) async {
    final prefs = _preferences ?? await SharedPreferences.getInstance();
    await prefs.setString(key, jsonEncode(snapshot.toJson()));
  }
}

class AuthResult {
  const AuthResult.success([this.message]) : ok = true;
  const AuthResult.failure(this.message) : ok = false;

  final bool ok;
  final String? message;
}

/// Offline-first local account service.
/// Note: Accounts are persisted locally on this device via SharedPreferences.
/// Production cloud authentication requires connecting an external auth API.
class AuthService extends ChangeNotifier {
  AuthService({
    required this._store,
    this.initialGuest = false,
  }) {
    if (initialGuest) {
      _snapshot = const AuthSnapshot(isGuestSession: true);
      _isLoaded = true;
    }
  }

  final AuthStore _store;
  final bool initialGuest;

  AuthSnapshot _snapshot = AuthSnapshot.empty();
  bool _isLoaded = false;

  static const AuthUser guestUser = AuthUser(
    id: 'guest',
    name: 'Guest Learner',
    email: 'local.guest@calloralang.app',
    passwordHash: '',
    isGuest: true,
  );

  bool get isLoaded => _isLoaded;

  bool get isAuthenticated => currentUser != null;

  AuthUser? get currentUser {
    if (_snapshot.isGuestSession) {
      final name = _snapshot.guestName.trim();
      return guestUser.copyWith(
        name: name.isEmpty ? guestUser.name : name,
      );
    }
    final id = _snapshot.activeUserId;
    if (id == null) return null;
    for (final user in _snapshot.users) {
      if (user.id == id) return user;
    }
    return null;
  }

  bool get hasRegisteredAccounts => _snapshot.users.isNotEmpty;

  static String? validateName(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Please enter your full name.';
    if (trimmed.length < 2) return 'Name must be at least 2 characters.';
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = (value ?? '').trim();
    if (trimmed.isEmpty) return 'Please enter your email address.';
    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(trimmed)) return 'Enter a valid email address.';
    return null;
  }

  static String? validatePassword(String? value) {
    final text = value ?? '';
    if (text.isEmpty) return 'Please enter your password.';
    if (text.length < 6) return 'Password must be at least 6 characters.';
    return null;
  }

  Future<void> load() async {
    if (initialGuest) return;
    try {
      _snapshot = await _store.load();
    } catch (_) {
      _snapshot = AuthSnapshot.empty();
    }
    _isLoaded = true;
    notifyListeners();
  }

  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final trimmedName = name.trim();
    if (validateName(trimmedName) != null) {
      return AuthResult.failure(validateName(trimmedName));
    }
    if (validateEmail(normalizedEmail) != null) {
      return AuthResult.failure(validateEmail(normalizedEmail));
    }
    if (validatePassword(password) != null) {
      return AuthResult.failure(validatePassword(password));
    }

    final exists = _snapshot.users.any(
      (user) => user.email.toLowerCase() == normalizedEmail,
    );
    if (exists) {
      return const AuthResult.failure(
        'An account with this email already exists on this device.',
      );
    }

    final id = 'u_${DateTime.now().microsecondsSinceEpoch}';
    final user = AuthUser(
      id: id,
      name: trimmedName,
      email: normalizedEmail,
      passwordHash: _hashPassword(normalizedEmail, password),
    );
    final next = AuthSnapshot(
      users: List<AuthUser>.unmodifiable([..._snapshot.users, user]),
      activeUserId: user.id,
      isGuestSession: false,
      guestName: _snapshot.guestName,
    );
    await _persist(next);
    return const AuthResult.success('Account created. Welcome to CalloraLang!');
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (validateEmail(normalizedEmail) != null) {
      return AuthResult.failure(validateEmail(normalizedEmail));
    }
    if (validatePassword(password) != null) {
      return AuthResult.failure(validatePassword(password));
    }

    AuthUser? found;
    for (final user in _snapshot.users) {
      if (user.email.toLowerCase() == normalizedEmail) {
        found = user;
        break;
      }
    }
    if (found == null) {
      return const AuthResult.failure(
        'No local account found for this email. Please sign up first.',
      );
    }

    final expected = _hashPassword(normalizedEmail, password);
    if (found.passwordHash != expected) {
      return const AuthResult.failure(
        'Incorrect password. Try again or use Forgot Password.',
      );
    }

    final next = AuthSnapshot(
      users: _snapshot.users,
      activeUserId: found.id,
      isGuestSession: false,
      guestName: _snapshot.guestName,
    );
    await _persist(next);
    return const AuthResult.success('Signed in successfully.');
  }

  Future<AuthResult> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (validateEmail(normalizedEmail) != null) {
      return AuthResult.failure(validateEmail(normalizedEmail));
    }
    if (validatePassword(newPassword) != null) {
      return AuthResult.failure(validatePassword(newPassword));
    }

    final index = _snapshot.users.indexWhere(
      (user) => user.email.toLowerCase() == normalizedEmail,
    );
    if (index == -1) {
      return const AuthResult.failure(
        'No account matches that email on this device.',
      );
    }

    final updated = List<AuthUser>.from(_snapshot.users);
    updated[index] = updated[index].copyWith(
      passwordHash: _hashPassword(normalizedEmail, newPassword),
    );
    final next = AuthSnapshot(
      users: List<AuthUser>.unmodifiable(updated),
      activeUserId: _snapshot.activeUserId,
      isGuestSession: _snapshot.isGuestSession,
      guestName: _snapshot.guestName,
    );
    await _persist(next);
    return const AuthResult.success(
      'Local password updated. You can sign in with your new password.',
    );
  }

  Future<AuthResult> updateProfileName(String newName) async {
    final current = currentUser;
    if (current == null) {
      return const AuthResult.failure('Sign in to customize your account profile.');
    }
    final validation = validateName(newName);
    if (validation != null) return AuthResult.failure(validation);
    final trimmed = newName.trim();

    if (current.isGuest) {
      await _persist(
        AuthSnapshot(
          users: _snapshot.users,
          activeUserId: null,
          isGuestSession: true,
          guestName: trimmed,
        ),
      );
      return const AuthResult.success('Profile name updated.');
    }

    final updated = _snapshot.users
        .map(
          (user) => user.id == current.id
              ? user.copyWith(name: trimmed)
              : user,
        )
        .toList(growable: false);
    await _persist(
      AuthSnapshot(
        users: List<AuthUser>.unmodifiable(updated),
        activeUserId: current.id,
        isGuestSession: false,
        guestName: _snapshot.guestName,
      ),
    );
    return const AuthResult.success('Profile name updated.');
  }

  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final current = currentUser;
    if (current == null || current.isGuest) {
      return const AuthResult.failure('Sign in to change your password.');
    }
    final currentHash = _hashPassword(current.email, currentPassword);
    if (currentHash != current.passwordHash) {
      return const AuthResult.failure('Current password is incorrect.');
    }
    final validation = validatePassword(newPassword);
    if (validation != null) return AuthResult.failure(validation);

    final updated = _snapshot.users
        .map(
          (user) => user.id == current.id
              ? user.copyWith(
                  passwordHash: _hashPassword(current.email, newPassword),
                )
              : user,
        )
        .toList(growable: false);
    await _persist(
      AuthSnapshot(
        users: List<AuthUser>.unmodifiable(updated),
        activeUserId: current.id,
        isGuestSession: false,
        guestName: _snapshot.guestName,
      ),
    );
    return const AuthResult.success('Password changed successfully.');
  }

  Future<void> continueAsGuest() async {
    await _persist(
      AuthSnapshot(
        users: _snapshot.users,
        activeUserId: null,
        isGuestSession: true,
        guestName: _snapshot.guestName,
      ),
    );
  }

  Future<void> logout() async {
    await _persist(
      AuthSnapshot(
        users: _snapshot.users,
        activeUserId: null,
        isGuestSession: false,
        guestName: _snapshot.guestName,
      ),
    );
  }

  Future<void> _persist(AuthSnapshot next) async {
    _snapshot = next;
    try {
      await _store.save(next);
    } catch (_) {
      // Keep in-memory session usable even if local storage fails.
    }
    notifyListeners();
  }

  /// Deterministic salted hash (FNV-1a 64-bit multi-round) to avoid storing
  /// plaintext passwords locally while remaining dependency-free.
  static String _hashPassword(String email, String password) {
    final input = 'calloralang_v1|$email|$password';
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    final bytes = utf8.encode(input);
    for (var round = 0; round < 4; round++) {
      for (final b in bytes) {
        h1 ^= b + round;
        h1 = (h1 * 0x01000193) & 0xffffffff;
        h2 ^= (b * 31) + h1 + round;
        h2 = ((h2 << 7) | (h2 >> 25)) & 0xffffffff;
      }
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}';
  }
}
