import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  test('registers user as JSON, avoids plaintext password, and authenticates', () async {
    final auth = AuthProvider();
    await auth.initialize();

    expect(auth.isAuthenticated, isFalse);

    final ok = await auth.register(
      name: 'Asha Verma',
      email: 'Asha@Volentra.org',
      password: 'Password1',
    );

    expect(ok, isTrue);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.currentUser?.name, 'Asha Verma');
    expect(auth.currentUser?.email, 'asha@volentra.org');
    expect(auth.errorMessage, isNull);

    final prefs = await SharedPreferences.getInstance();
    final rawUsers = prefs.getString(AuthProvider.usersStorageKey);
    final rawCurrent = prefs.getString(AuthProvider.currentUserStorageKey);

    expect(rawUsers, isNotNull);
    expect(rawUsers!.contains('Password1'), isFalse);
    expect(rawCurrent, isNotNull);
    expect(rawCurrent!.contains('passwordHash'), isFalse);
    expect(jsonDecode(rawCurrent)['email'], 'asha@volentra.org');
  });

  test('rejects duplicate registration email case-insensitively', () async {
    final auth = AuthProvider();
    await auth.register(
      name: 'Asha Verma',
      email: 'asha@volentra.org',
      password: 'Password1',
    );

    final duplicate = await auth.register(
      name: 'Other Name',
      email: 'ASHA@volentra.org',
      password: 'Password2',
    );

    expect(duplicate, isFalse);
    expect(auth.errorMessage, contains('already exists'));
    expect(auth.registeredUsers, hasLength(1));
  });

  test('logout clears active session while preserving registered users', () async {
    final auth = AuthProvider();
    await auth.register(
      name: 'Asha Verma',
      email: 'asha@volentra.org',
      password: 'Password1',
    );

    await auth.logout();
    expect(auth.isAuthenticated, isFalse);
    expect(auth.currentUser, isNull);
    expect(auth.registeredUsers, hasLength(1));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(AuthProvider.currentUserStorageKey), isNull);
    expect(prefs.getString(AuthProvider.usersStorageKey), isNotNull);
  });

  test('login succeeds with valid credentials and rejects invalid ones', () async {
    final auth = AuthProvider();
    await auth.register(
      name: 'Asha Verma',
      email: 'asha@volentra.org',
      password: 'Password1',
    );
    await auth.logout();

    final wrongPassword = await auth.login(
      email: 'asha@volentra.org',
      password: 'WrongPassword1',
    );
    expect(wrongPassword, isFalse);
    expect(auth.errorMessage, contains('Incorrect password'));

    final unknownEmail = await auth.login(
      email: 'nobody@volentra.org',
      password: 'Password1',
    );
    expect(unknownEmail, isFalse);
    expect(auth.errorMessage, contains('No account found'));

    final success = await auth.login(
      email: 'asha@volentra.org',
      password: 'Password1',
    );
    expect(success, isTrue);
    expect(auth.isAuthenticated, isTrue);
    expect(auth.currentUser?.email, 'asha@volentra.org');
  });

  test('restores persisted session on initialize and respects rememberMe=false', () async {
    final first = AuthProvider();
    await first.register(
      name: 'Asha Verma',
      email: 'asha@volentra.org',
      password: 'Password1',
    );

    final restored = AuthProvider();
    await restored.initialize();
    expect(restored.isAuthenticated, isTrue);
    expect(restored.currentUser?.email, 'asha@volentra.org');

    await restored.logout();
    final ephemeralLogin = await restored.login(
      email: 'asha@volentra.org',
      password: 'Password1',
      rememberMe: false,
    );
    expect(ephemeralLogin, isTrue);
    expect(restored.isAuthenticated, isTrue);

    final afterRestart = AuthProvider();
    await afterRestart.initialize();
    expect(afterRestart.isAuthenticated, isFalse);
  });

  test('handles corrupted JSON storage gracefully', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      AuthProvider.usersStorageKey: '{not valid json',
      AuthProvider.currentUserStorageKey: '[]',
    });

    final auth = AuthProvider();
    await auth.initialize();

    expect(auth.isInitialized, isTrue);
    expect(auth.isAuthenticated, isFalse);
    expect(auth.registeredUsers, isEmpty);
  });
}
