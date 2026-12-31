import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_model.dart';
import '../utils/validators.dart';

/// Internal credential wrapper persisted as JSON in [SharedPreferences].
class _StoredAccount {
  const _StoredAccount({
    required this.user,
    required this.salt,
    required this.passwordHash,
  });

  final UserModel user;
  final String salt;
  final String passwordHash;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'user': user.toJson(),
      'salt': salt,
      'passwordHash': passwordHash,
    };
  }

  factory _StoredAccount.fromJson(Map<String, dynamic> json) {
    final userJson = json['user'];
    final salt = json['salt'];
    final passwordHash = json['passwordHash'];

    if (userJson is! Map<String, dynamic> ||
        salt is! String ||
        passwordHash is! String) {
      throw const FormatException('Invalid stored account JSON payload.');
    }

    return _StoredAccount(
      user: UserModel.fromJson(userJson),
      salt: salt,
      passwordHash: passwordHash,
    );
  }
}

/// Local authentication provider backed by [SharedPreferences] JSON storage.
///
/// Manages user registration, login, logout, session restoration, and
/// salted SHA-256 credential hashing without requiring a remote backend.
class AuthProvider extends ChangeNotifier {
  AuthProvider({this._preferences});

  /// JSON array key storing registered accounts locally.
  static const String usersStorageKey = 'volentra_registered_users_v1';

  /// JSON object key storing the currently signed-in [UserModel].
  static const String currentUserStorageKey = 'volentra_current_user_v1';

  SharedPreferences? _preferences;
  final List<_StoredAccount> _accounts = <_StoredAccount>[];
  final Random _random = Random.secure();

  UserModel? _currentUser;
  bool _isInitialized = false;
  bool _isLoading = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isInitialized => _isInitialized;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Unmodifiable view of registered users without password hashes or salts.
  List<UserModel> get registeredUsers =>
      List<UserModel>.unmodifiable(_accounts.map((account) => account.user));

  Future<SharedPreferences> _getPrefs() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  /// Loads stored accounts and restores any persisted active user session.
  Future<void> initialize() async {
    if (_isInitialized) return;
    _setLoading(true);
    try {
      final prefs = await _getPrefs();
      _accounts
        ..clear()
        ..addAll(_readAccounts(prefs));
      _currentUser = _readCurrentUser(prefs);
      _errorMessage = null;
    } catch (_) {
      _accounts.clear();
      _currentUser = null;
      _errorMessage = 'Unable to restore local account data.';
    } finally {
      _isInitialized = true;
      _setLoading(false);
    }
  }

  /// Registers a new local user, persists the JSON record, and signs them in.
  ///
  /// Returns `true` on success, or `false` with [errorMessage] populated.
  Future<bool> register({
    required String name,
    required String email,
    required String password,
    String role = 'volunteer',
  }) async {
    await _ensureInitialized();
    _setLoading(true);
    _errorMessage = null;

    try {
      final nameError = Validators.validateName(name);
      if (nameError != null) {
        _errorMessage = nameError;
        return false;
      }

      final emailError = Validators.validateEmail(email);
      if (emailError != null) {
        _errorMessage = emailError;
        return false;
      }

      final passwordError = Validators.validatePassword(password);
      if (passwordError != null) {
        _errorMessage = passwordError;
        return false;
      }

      final normalizedEmail = _normalizeEmail(email);
      final alreadyExists = _accounts.any(
        (account) => _normalizeEmail(account.user.email) == normalizedEmail,
      );
      if (alreadyExists) {
        _errorMessage = 'An account with this email already exists.';
        return false;
      }

      final user = UserModel(
        id: _generateUserId(),
        name: name.trim(),
        email: normalizedEmail,
        createdAt: DateTime.now().toUtc(),
        role: role.trim().isEmpty ? 'volunteer' : role.trim(),
      );
      final salt = _generateSalt();
      final passwordHash = _hashPassword(password, salt);

      _accounts.add(
        _StoredAccount(
          user: user,
          salt: salt,
          passwordHash: passwordHash,
        ),
      );

      final prefs = await _getPrefs();
      await _writeAccounts(prefs);
      await _writeCurrentUser(prefs, user);
      _currentUser = user;
      return true;
    } catch (_) {
      _errorMessage = 'Could not save account locally. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Authenticates against locally stored JSON accounts.
  ///
  /// When [rememberMe] is `true` (default), the active user session is stored
  /// in [SharedPreferences]. When `false`, any previously persisted session key
  /// is removed while keeping the user authenticated in memory.
  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    await _ensureInitialized();
    _setLoading(true);
    _errorMessage = null;

    try {
      final emailError = Validators.validateEmail(email);
      if (emailError != null) {
        _errorMessage = emailError;
        return false;
      }

      final passwordError = Validators.validateLoginPassword(password);
      if (passwordError != null) {
        _errorMessage = passwordError;
        return false;
      }

      final normalizedEmail = _normalizeEmail(email);
      _StoredAccount? match;
      for (final account in _accounts) {
        if (_normalizeEmail(account.user.email) == normalizedEmail) {
          match = account;
          break;
        }
      }

      if (match == null) {
        _errorMessage = 'No account found for that email address.';
        return false;
      }

      final expectedHash = match.passwordHash;
      final providedHash = _hashPassword(password, match.salt);
      if (!_constantTimeEquals(expectedHash, providedHash)) {
        _errorMessage = 'Incorrect password. Please try again.';
        return false;
      }

      final prefs = await _getPrefs();
      if (rememberMe) {
        await _writeCurrentUser(prefs, match.user);
      } else {
        await prefs.remove(currentUserStorageKey);
      }
      _currentUser = match.user;
      return true;
    } catch (_) {
      _errorMessage = 'Could not sign in right now. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  /// Signs out the current user and clears the persisted active session while
  /// keeping registered local accounts intact.
  Future<void> logout() async {
    await _ensureInitialized();
    _setLoading(true);
    _errorMessage = null;
    try {
      final prefs = await _getPrefs();
      await prefs.remove(currentUserStorageKey);
      _currentUser = null;
    } finally {
      _setLoading(false);
    }
  }

  /// Clears the latest transient authentication error message.
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  List<_StoredAccount> _readAccounts(SharedPreferences prefs) {
    final raw = prefs.getString(usersStorageKey);
    if (raw == null || raw.isEmpty) return <_StoredAccount>[];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return <_StoredAccount>[];
      final parsed = <_StoredAccount>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          parsed.add(_StoredAccount.fromJson(item));
        }
      }
      return parsed;
    } catch (_) {
      return <_StoredAccount>[];
    }
  }

  UserModel? _readCurrentUser(SharedPreferences prefs) {
    final raw = prefs.getString(currentUserStorageKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      return UserModel.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> _writeAccounts(SharedPreferences prefs) async {
    final encoded = jsonEncode(
      _accounts.map((account) => account.toJson()).toList(growable: false),
    );
    await prefs.setString(usersStorageKey, encoded);
  }

  Future<void> _writeCurrentUser(SharedPreferences prefs, UserModel user) async {
    await prefs.setString(currentUserStorageKey, jsonEncode(user.toJson()));
  }

  String _normalizeEmail(String email) => email.trim().toLowerCase();

  String _generateUserId() {
    final bytes = List<int>.generate(12, (_) => _random.nextInt(256));
    return 'usr_${base64UrlEncode(bytes).replaceAll('=', '')}';
  }

  String _generateSalt() {
    final bytes = List<int>.generate(16, (_) => _random.nextInt(256));
    return base64UrlEncode(bytes);
  }

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt:$password');
    return sha256.convert(bytes).toString();
  }

  bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }
}
