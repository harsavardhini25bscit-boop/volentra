import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/app.dart';
import 'package:rainwater_calculator/models/user_model.dart';
import 'package:rainwater_calculator/providers/auth_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows loading indicator before auth initialization completes', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final auth = AuthProvider();

    await tester.pumpWidget(VolentraApp(authProvider: auth));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Checking your session…'), findsOneWidget);
  });

  testWidgets('routes signed-out user to WelcomeScreen after initialize', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final auth = AuthProvider();

    await tester.pumpWidget(VolentraApp(authProvider: auth));
    await auth.initialize();
    await tester.pumpAndSettle();

    expect(find.text('Volentra'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('automatically navigates to BoardScreen when session persists', (
    tester,
  ) async {
    final user = UserModel(
      id: 'usr_demo1',
      name: 'Asha Verma',
      email: 'asha@volentra.org',
      createdAt: DateTime.utc(2026, 12, 31),
    );
    SharedPreferences.setMockInitialValues(<String, Object>{
      AuthProvider.currentUserStorageKey: jsonEncode(user.toJson()),
    });
    final auth = AuthProvider();

    await tester.pumpWidget(VolentraApp(authProvider: auth));
    await auth.initialize();
    await tester.pumpAndSettle();

    expect(find.text('Volentra Board'), findsOneWidget);
    expect(find.textContaining(', Asha'), findsOneWidget);
    expect(find.text('Current Account Data'), findsOneWidget);
    expect(find.text('asha@volentra.org'), findsOneWidget);
  });
}
