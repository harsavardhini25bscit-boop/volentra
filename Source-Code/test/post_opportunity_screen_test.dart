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
      expect(find.text('Save'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
    },
  );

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
}
