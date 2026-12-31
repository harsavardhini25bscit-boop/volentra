import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rainwater_calculator/models/opportunity_model.dart';
import 'package:rainwater_calculator/theme/app-theme.dart';
import 'package:rainwater_calculator/widgets/opportunity_card.dart';

void main() {
  testWidgets(
    'displays title, phase badge, request status, contact, and target data',
    (tester) async {
      final opportunity = SampleOpportunities.byPhase(OpportunityPhase.action)
          .first;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: OpportunityCard(
              opportunity: opportunity,
              requestStatus: OpportunityRequestStatus.assigned,
              participantContact: 'Meera · +91 98765 43210',
              targetDate: DateTime(2027, 1, 10),
            ),
          ),
        ),
      );

      expect(find.text(opportunity.title), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
      expect(find.text('Assigned'), findsOneWidget);
      expect(find.text('Meera · +91 98765 43210'), findsOneWidget);
      expect(find.text('10 Jan 2027'), findsOneWidget);
      expect(
        find.text(
          '${opportunity.volunteersJoined}/${opportunity.volunteersNeeded} volunteers',
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'toggles green check icon, strikethrough, opacity, and Open/Closed status',
    (tester) async {
      final opportunity = SampleOpportunities.all.first;
      bool? toggledValue;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: OpportunityCard(
              opportunity: opportunity,
              isCompleted: false,
              onToggleCompleted: (value) => toggledValue = value,
            ),
          ),
        ),
      );

      expect(find.text('Open'), findsOneWidget);
      expect(find.byIcon(Icons.radio_button_unchecked_rounded), findsOneWidget);
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        1.0,
      );

      await tester.tap(find.byIcon(Icons.radio_button_unchecked_rounded));
      await tester.pump();
      expect(toggledValue, isTrue);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: OpportunityCard(
              opportunity: opportunity,
              isCompleted: true,
              onToggleCompleted: (value) => toggledValue = value,
            ),
          ),
        ),
      );

      expect(find.text('Closed'), findsOneWidget);
      final checkIcon = tester.widget<Icon>(
        find.byIcon(Icons.check_circle_rounded),
      );
      expect(checkIcon.color, VolentraSemanticColors.light.success);
      final titleText = tester.widget<Text>(find.text(opportunity.title));
      expect(titleText.style?.decoration, TextDecoration.lineThrough);
      expect(
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity,
        lessThan(1.0),
      );

      await tester.tap(find.byIcon(Icons.check_circle_rounded));
      await tester.pump();
      expect(toggledValue, isFalse);
    },
  );
}
