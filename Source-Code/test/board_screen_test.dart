import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:rainwater_calculator/models/opportunity_model.dart';
import 'package:rainwater_calculator/models/user_model.dart';
import 'package:rainwater_calculator/providers/auth_provider.dart';
import 'package:rainwater_calculator/providers/opportunities_provider.dart';
import 'package:rainwater_calculator/screens/board_screen.dart';
import 'package:rainwater_calculator/screens/post_opportunity_screen.dart';
import 'package:rainwater_calculator/theme/app-theme.dart';
import 'package:rainwater_calculator/widgets/opportunity_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Widget> wrapWithProviders({
    required Widget child,
    OpportunitiesProvider? opportunitiesProvider,
  }) async {
    final user = UserModel(
      id: 'usr_123',
      name: 'Asha Verma',
      email: 'asha@volentra.org',
      createdAt: DateTime.utc(2026, 12, 10),
    );
    SharedPreferences.setMockInitialValues(<String, Object>{
      AuthProvider.currentUserStorageKey: jsonEncode(user.toJson()),
    });
    final auth = AuthProvider();
    await auth.initialize();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
        ChangeNotifierProvider<OpportunitiesProvider>.value(
          value: opportunitiesProvider ?? OpportunitiesProvider(),
        ),
      ],
      child: MaterialApp(theme: AppTheme.light, home: child),
    );
  }

  testWidgets('displays personalised greeting, current date, and user data', (
    tester,
  ) async {
    await tester.pumpWidget(
      await wrapWithProviders(
        child: BoardScreen(now: DateTime(2026, 12, 31, 14, 30)),
      ),
    );

    expect(find.text('Good afternoon, Asha'), findsOneWidget);
    expect(find.text('Thursday, 31 December 2026'), findsWidgets);
    expect(find.text('Current Account Data'), findsOneWidget);
    expect(find.text('Asha Verma'), findsOneWidget);
    expect(find.text('asha@volentra.org'), findsOneWidget);
    expect(find.text('10 Dec 2026'), findsOneWidget);
  });

  testWidgets('shows confirmation dialog on logout and handles cancel/confirm', (
    tester,
  ) async {
    var logoutCount = 0;

    await tester.pumpWidget(
      await wrapWithProviders(
        child: BoardScreen(
          now: DateTime(2026, 12, 31, 9, 0),
          onLogout: () => logoutCount++,
        ),
      ),
    );

    // Tap AppBar logout button -> cancel
    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();

    expect(find.text('Log out of Volentra?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(logoutCount, 0);

    // Tap again -> confirm
    await tester.tap(find.byTooltip('Log out'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Log out'),
      ),
    );
    await tester.pumpAndSettle();
    expect(logoutCount, 1);
  });

  testWidgets('displays opportunities via ListView.separated and toggles state',
      (tester) async {
    final samples = SampleOpportunities.all;

    await tester.pumpWidget(
      await wrapWithProviders(
        child: BoardScreen(now: DateTime(2026, 12, 31, 14, 30)),
      ),
    );

    expect(find.byType(ListView), findsOneWidget);
    expect(find.byType(OpportunityCard), findsNWidgets(samples.length));
    expect(find.text(samples.first.title), findsOneWidget);

    final firstToggle = find.descendant(
      of: find.byType(OpportunityCard).first,
      matching: find.byIcon(Icons.radio_button_unchecked_rounded),
    );
    await tester.ensureVisible(firstToggle);
    await tester.tap(firstToggle);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(OpportunityCard).first,
        matching: find.text('Closed'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(OpportunityCard).first,
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
    );

    // Toggle back to Open
    await tester.tap(
      find.descendant(
        of: find.byType(OpportunityCard).first,
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(OpportunityCard).first,
        matching: find.text('Open'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('FAB navigates to PostOpportunityScreen', (
    tester,
  ) async {
    await tester.pumpWidget(
      await wrapWithProviders(
        child: BoardScreen(now: DateTime(2026, 12, 31, 14, 30)),
      ),
    );

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byType(PostOpportunityScreen), findsOneWidget);
    expect(find.text('Post Opportunity'), findsOneWidget);
  });
}
