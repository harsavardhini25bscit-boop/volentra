import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/models/opportunity_model.dart';
import 'package:rainwater_calculator/screens/post_opportunity_screen.dart';
import 'package:rainwater_calculator/theme/app-theme.dart';
import 'package:rainwater_calculator/widgets/opportunity_card.dart';

void main() {
  testWidgets(
    'renders title, phase, location, contact, status, notes, Save and Cancel',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const PostOpportunityScreen(),
        ),
      );

      expect(find.text('Title'), findsOneWidget);
      expect(find.text('Phase'), findsOneWidget);
      expect(find.text('Location'), findsOneWidget);
      expect(find.text('Participant contact'), findsOneWidget);
      expect(find.text('Request status'), findsOneWidget);
      expect(find.text('Notes'), findsOneWidget);
      expect(find.text('Needed by date'), findsOneWidget);
      expect(find.text('Past dates disabled'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    },
  );

  testWidgets('defaults Needed by date to tomorrow and prevents past dates', (
    tester,
  ) async {
    final fixedToday = DateTime(2026, 12, 15, 10, 0);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: PostOpportunityScreen(now: fixedToday),
      ),
    );

    // Defaults to tomorrow (16 Dec 2026).
    expect(find.text('16 Dec 2026'), findsOneWidget);

    await tester.ensureVisible(find.text('Needed by date'));
    await tester.tap(find.text('Needed by date'));
    await tester.pumpAndSettle();

    final picker = tester.widget<CalendarDatePicker>(
      find.byType(CalendarDatePicker),
    );
    expect(picker.firstDate, DateTime(2026, 12, 15));
    expect(picker.initialDate, DateTime(2026, 12, 16));
    expect(
      picker.selectableDayPredicate!(DateTime(2026, 12, 14)),
      isFalse,
    );
    expect(
      picker.selectableDayPredicate!(DateTime(2026, 12, 15)),
      isTrue,
    );
    expect(
      picker.selectableDayPredicate!(DateTime(2026, 12, 20)),
      isTrue,
    );

    // Select a future date (20) and confirm OK updates the displayed date.
    await tester.tap(find.text('20'));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(find.text('20 Dec 2026'), findsOneWidget);
  });

  testWidgets('validates required fields and returns PostedOpportunity on Save',
      (tester) async {
    PostedOpportunity? saved;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  saved = await Navigator.of(context).push<PostedOpportunity>(
                    MaterialPageRoute<PostedOpportunity>(
                      builder: (_) => const PostOpportunityScreen(),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    // Tapping Save while empty should show validation errors and remain on screen.
    final saveButton = find.text('Save');
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();
    expect(find.byType(PostOpportunityScreen), findsOneWidget);
    expect(saved, isNull);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Emergency water check',
    );
    await tester.ensureVisible(find.text('Action'));
    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'Ward 2 Relief Camp',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Participant contact'),
      'Meera · +91 98765 43210',
    );
    await tester.ensureVisible(find.text('Request status'));
    await tester.tap(find.byType(DropdownButtonFormField<OpportunityRequestStatus>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approved').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Notes'),
      'Bring water testing strips and ID badges.',
    );

    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(saved, isNotNull);
    expect(saved!.opportunity.title, 'Emergency water check');
    expect(saved!.opportunity.phase, OpportunityPhase.action);
    expect(saved!.opportunity.location, 'Ward 2 Relief Camp');
    expect(saved!.participantContact, 'Meera · +91 98765 43210');
    expect(saved!.requestStatus, OpportunityRequestStatus.approved);
    expect(
      saved!.opportunity.summary,
      'Bring water testing strips and ID badges.',
    );
  });

  testWidgets('Cancel pops screen without saving', (tester) async {
    var didReturnNull = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  final result =
                      await Navigator.of(context).push<PostedOpportunity>(
                    MaterialPageRoute<PostedOpportunity>(
                      builder: (_) => const PostOpportunityScreen(),
                    ),
                  );
                  didReturnNull = result == null;
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    final cancelButton = find.text('Cancel');
    await tester.ensureVisible(cancelButton);
    await tester.tap(cancelButton);
    await tester.pumpAndSettle();

    expect(find.byType(PostOpportunityScreen), findsNothing);
    expect(didReturnNull, isTrue);
  });

  testWidgets('prefills fields in edit mode, preserves ID, and confirms delete',
      (tester) async {
    final existing = SampleOpportunities.all.first;
    PostedOpportunity? saved;
    var deleted = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  saved = await Navigator.of(context).push<PostedOpportunity>(
                    MaterialPageRoute<PostedOpportunity>(
                      builder: (_) => PostOpportunityScreen(
                        initialOpportunity: existing,
                        initialParticipantContact: 'Kiran · +91 98765 00001',
                        initialRequestStatus: OpportunityRequestStatus.assigned,
                        onDelete: () => deleted = true,
                      ),
                    ),
                  );
                },
                child: const Text('Edit'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Opportunity'), findsOneWidget);
    expect(find.text(existing.title), findsOneWidget);
    expect(find.text(existing.location), findsOneWidget);
    expect(find.text('Kiran · +91 98765 00001'), findsOneWidget);
    expect(find.text(existing.summary), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Title'),
      'Updated risk audit',
    );
    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(saved, isNotNull);
    expect(saved!.opportunity.id, existing.id);
    expect(saved!.opportunity.title, 'Updated risk audit');
    expect(saved!.participantContact, 'Kiran · +91 98765 00001');
    expect(saved!.requestStatus, OpportunityRequestStatus.assigned);

    // Re-open in edit mode and confirm delete dialog cancel -> confirm.
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete opportunity'));
    await tester.pumpAndSettle();
    expect(find.text('Delete opportunity?'), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Cancel'),
      ),
    );
    await tester.pumpAndSettle();
    expect(deleted, isFalse);

    await tester.tap(find.byTooltip('Delete opportunity'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text('Delete'),
      ),
    );
    await tester.pumpAndSettle();
    expect(deleted, isTrue);
  });
}
