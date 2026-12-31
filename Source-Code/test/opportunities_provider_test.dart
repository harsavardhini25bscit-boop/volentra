import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/opportunity_model.dart';
import 'package:rainwater_calculator/providers/opportunities_provider.dart';
import 'package:rainwater_calculator/widgets/opportunity_card.dart';

void main() {
  test('seeds with six sample disaster-management opportunities', () {
    final provider = OpportunitiesProvider();
    expect(provider.totalCount, 6);
    expect(provider.opportunities, hasLength(6));
    expect(provider.actionCount, 2);
    expect(provider.completedCount, 0);
  });

  test('addOpportunity validates inputs and assigns unique IDs', () {
    final provider = OpportunitiesProvider(now: DateTime(2026, 12, 31));
    var notifyCount = 0;
    provider.addListener(() => notifyCount++);

    final invalidTitle = provider.addOpportunity(
      title: 'Hi',
      phase: OpportunityPhase.action,
      location: 'Ward 1',
      participantContact: 'Asha · 99999',
      notes: 'Urgent help needed.',
    );
    expect(invalidTitle, isNull);
    expect(provider.errorMessage, isNotNull);

    final pastDate = provider.addOpportunity(
      title: 'Flood cleanup',
      phase: OpportunityPhase.action,
      location: 'Ward 1',
      participantContact: 'Asha · 99999',
      notes: 'Bring boots.',
      neededByDate: DateTime(2026, 12, 30),
    );
    expect(pastDate, isNull);
    expect(provider.errorMessage, contains('past'));

    final first = provider.addOpportunity(
      title: 'Shelter water check',
      phase: OpportunityPhase.readiness,
      location: 'North Hall',
      participantContact: 'Meera · +91 98765 43210',
      notes: 'Inspect filtration units.',
      requestStatus: OpportunityRequestStatus.approved,
    );
    final second = provider.addOpportunity(
      title: 'Shelter water check',
      phase: OpportunityPhase.readiness,
      location: 'North Hall',
      participantContact: 'Meera · +91 98765 43210',
      notes: 'Second shift.',
      requestStatus: OpportunityRequestStatus.completed,
    );

    expect(first, isNotNull);
    expect(second, isNotNull);
    expect(first!.id, isNot(second!.id));
    expect(provider.errorMessage, isNull);
    expect(provider.opportunities.first, second);
    expect(provider.contactFor(first), 'Meera · +91 98765 43210');
    expect(provider.statusFor(first), OpportunityRequestStatus.approved);
    expect(provider.isCompleted(second.id), isTrue);
    expect(provider.totalCount, 8);
    expect(notifyCount, greaterThanOrEqualTo(4));
  });

  test('toggleCompleted updates status and notifies listeners', () {
    final provider = OpportunitiesProvider();
    final target = provider.opportunities.first;
    var notified = false;
    provider.addListener(() => notified = true);

    provider.toggleCompleted(target.id, true);
    expect(notified, isTrue);
    expect(provider.isCompleted(target.id), isTrue);
    expect(provider.statusFor(target), OpportunityRequestStatus.completed);
    expect(provider.completedCount, 1);

    provider.toggleCompleted(target.id, false);
    expect(provider.isCompleted(target.id), isFalse);
    expect(provider.completedCount, 0);
  });
}
