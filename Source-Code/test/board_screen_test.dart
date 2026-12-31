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

  testWidgets('displays sections with counts and toggles item into Completed',
      (tester) async {
    final samples = SampleOpportunities.all;
    final ref = DateTime(2026, 12, 31, 14, 30);

    await tester.pumpWidget(
      await wrapWithProviders(
        child: BoardScreen(now: ref),
      ),
    );

    expect(find.byType(ListView), findsWidgets);
    expect(find.byType(OpportunityCard), findsNWidgets(samples.length));
    expect(find.text('Urgent'), findsOneWidget);
    expect(find.text('Needed Today'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Completed'), findsWidgets);

    final targetTitle =
        SampleOpportunities.byPhase(OpportunityPhase.action).first.title;
    final targetCard = find.ancestor(
      of: find.text(targetTitle),
      matching: find.byType(OpportunityCard),
    );
    final targetToggle = find.descendant(
      of: targetCard,
      matching: find.byIcon(Icons.radio_button_unchecked_rounded),
    );
    await tester.ensureVisible(targetToggle);
    await tester.tap(targetToggle);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: targetCard, matching: find.text('Closed')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: targetCard,
        matching: find.byIcon(Icons.check_circle_rounded),
      ),
      findsOneWidget,
    );

    // Toggle back to Open
    final reopenToggle = find.descendant(
      of: targetCard,
      matching: find.byIcon(Icons.check_circle_rounded),
    );
    await tester.ensureVisible(reopenToggle);
    await tester.tap(reopenToggle);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: targetCard, matching: find.text('Open')),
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

  testWidgets('edits an opportunity and deletes only after confirmation', (
    tester,
  ) async {
    final samples = SampleOpportunities.all;
    final ref = DateTime(2026, 12, 31, 14, 30);
    final firstTitle = samples.first.title;
    final targetCard = find.ancestor(
      of: find.text(firstTitle),
      matching: find.byType(OpportunityCard),
    );

    await tester.pumpWidget(
      await wrapWithProviders(
        child: BoardScreen(now: ref),
      ),
    );

    // Open edit mode from the target card's edit icon.
    final editIcon = find.descendant(
      of: targetCard,
      matching: find.byTooltip('Edit opportunity'),
    );
    await tester.ensureVisible(editIcon);
    await tester.tap(editIcon);
    await tester.pumpAndSettle();

    expect(find.text('Edit Opportunity'), findsOneWidget);
    expect(find.text(firstTitle), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Renamed drainage audit',
    );
    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.text('Renamed drainage audit'), findsOneWidget);

    final renamedCard = find.ancestor(
      of: find.text('Renamed drainage audit'),
      matching: find.byType(OpportunityCard),
    );
    // Trigger delete dialog -> Cancel keeps the item.
    final deleteIcon = find.descendant(
      of: renamedCard,
      matching: find.byTooltip('Delete opportunity'),
    );
    await tester.ensureVisible(deleteIcon);
    await tester.tap(deleteIcon);
    await tester.pumpAndSettle();

    expect(find.text('Delete opportunity?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Renamed drainage audit'), findsOneWidget);

    // Trigger delete dialog -> Confirm removes the item.
    await tester.tap(deleteIcon);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Renamed drainage audit'), findsNothing);
    expect(find.byType(OpportunityCard), findsNWidgets(samples.length - 1));
  });

  testWidgets(
      'filter chips show live counts, filter sections, and update resolved progress',
      (tester) async {
    final samples = SampleOpportunities.all;
    final ref = DateTime(2026, 12, 31, 14, 30);

    await tester.pumpWidget(
      await wrapWithProviders(
        child: BoardScreen(now: ref),
      ),
    );

    expect(find.text('Resolved progress'), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);
    expect(find.text('All (6)'), findsOneWidget);
    expect(find.text('Urgent (0)'), findsOneWidget);
    expect(find.text('Today (2)'), findsOneWidget);
    expect(find.text('Upcoming (4)'), findsOneWidget);
    expect(find.text('Done (0)'), findsOneWidget);

    // Filter to Today (2 cards).
    final todayChip = find.widgetWithText(FilterChip, 'Today (2)');
    await tester.ensureVisible(todayChip);
    await tester.tap(todayChip);
    await tester.pumpAndSettle();

    expect(find.text('Needed Today'), findsOneWidget);
    expect(find.text('Upcoming'), findsNothing);
    expect(find.byType(OpportunityCard), findsNWidgets(2));

    // Toggle one Today card complete -> counts & progress update live.
    final toggleIcon = find.descendant(
      of: find.byType(OpportunityCard).first,
      matching: find.byIcon(Icons.radio_button_unchecked_rounded),
    );
    await tester.ensureVisible(toggleIcon);
    await tester.tap(toggleIcon);
    await tester.pumpAndSettle();

    expect(find.text('17%'), findsOneWidget);
    expect(find.text('Today (1)'), findsOneWidget);
    expect(find.text('Done (1)'), findsOneWidget);
    expect(find.byType(OpportunityCard), findsOneWidget);

    // Switch to Done chip to view the completed item.
    final doneChip = find.widgetWithText(FilterChip, 'Done (1)');
    await tester.ensureVisible(doneChip);
    await tester.tap(doneChip);
    await tester.pumpAndSettle();
    expect(find.byType(OpportunityCard), findsOneWidget);

    // Tap active Done chip again -> resets to All.
    await tester.tap(doneChip);
    await tester.pumpAndSettle();
    expect(find.byType(OpportunityCard), findsNWidgets(samples.length));
  });

  testWidgets('shows polished empty state with Post button and supports refresh',
      (tester) async {
    final emptyProvider = OpportunitiesProvider(initialOpportunities: const []);
    final ref = DateTime(2026, 12, 31, 14, 30);

    await tester.pumpWidget(
      await wrapWithProviders(
        opportunitiesProvider: emptyProvider,
        child: BoardScreen(now: ref),
      ),
    );

    expect(find.text('No volunteer opportunities yet'), findsOneWidget);
    expect(find.text('Post first opportunity'), findsOneWidget);
    expect(find.byType(RefreshIndicator), findsOneWidget);

    await tester.ensureVisible(find.text('Post first opportunity'));
    await tester.tap(find.text('Post first opportunity'));
    await tester.pumpAndSettle();
    expect(find.byType(PostOpportunityScreen), findsOneWidget);
  });

  testWidgets('shows filter empty state actions and resets filter to All', (
    tester,
  ) async {
    final ref = DateTime(2026, 12, 31, 14, 30);

    await tester.pumpWidget(
      await wrapWithProviders(
        child: BoardScreen(now: ref),
      ),
    );

    final urgentChip = find.widgetWithText(FilterChip, 'Urgent (0)');
    await tester.ensureVisible(urgentChip);
    await tester.tap(urgentChip);
    await tester.pumpAndSettle();

    expect(find.text('No overdue requests right now.'), findsOneWidget);
    expect(find.text('Add opportunity'), findsOneWidget);
    expect(find.text('Show all'), findsOneWidget);

    await tester.tap(find.text('Show all'));
    await tester.pumpAndSettle();
    expect(find.byType(OpportunityCard), findsNWidgets(6));
  });
}
