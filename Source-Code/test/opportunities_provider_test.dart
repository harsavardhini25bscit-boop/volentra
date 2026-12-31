import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/opportunity_model.dart';
import 'package:rainwater_calculator/providers/opportunities_provider.dart';
import 'package:rainwater_calculator/widgets/opportunity_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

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

  test('toggleComplete updates status between Closed and Open and notifies', () {
    final provider = OpportunitiesProvider();
    final target = provider.opportunities.first;
    var notified = false;
    provider.addListener(() => notified = true);

    provider.toggleComplete(target.id);
    expect(notified, isTrue);
    expect(provider.isCompleted(target.id), isTrue);
    expect(provider.statusFor(target), OpportunityRequestStatus.closed);
    expect(provider.completedCount, 1);

    provider.toggleComplete(target.id);
    expect(provider.isCompleted(target.id), isFalse);
    expect(provider.statusFor(target), OpportunityRequestStatus.open);
    expect(provider.completedCount, 0);
  });

  test('persists and loads JSON records separately per logged-in user',
      () async {
    expect(
      OpportunitiesProvider.storageKeyForUser('usr_a'),
      isNot(OpportunitiesProvider.storageKeyForUser('usr_b')),
    );

    final provider = OpportunitiesProvider(now: DateTime(2026, 12, 31));

    // User A creates a custom opportunity and marks a sample completed.
    await provider.loadForUser('usr_a');
    final addedA = provider.addOpportunity(
      title: 'User A shelter check',
      phase: OpportunityPhase.action,
      location: 'East School',
      participantContact: 'Asha · 11111',
      notes: 'Verify drinking water.',
      requestStatus: OpportunityRequestStatus.approved,
    )!;
    final sampleId = SampleOpportunities.all.first.id;
    provider.toggleCompleted(sampleId, true);
    await provider.saveForCurrentUser();

    // Switching to User B loads fresh defaults with no data from User A.
    await provider.loadForUser('usr_b');
    expect(provider.totalCount, 6);
    expect(provider.isCompleted(sampleId), isFalse);
    expect(
      provider.opportunities.any((opp) => opp.title == 'User A shelter check'),
      isFalse,
    );

    final addedB = provider.addOpportunity(
      title: 'User B radio drill',
      phase: OpportunityPhase.readiness,
      location: 'West Hub',
      participantContact: 'Ravi · 22222',
      notes: 'Test relay channel 4.',
    )!;
    await provider.saveForCurrentUser();

    // Logging out resets in-memory state cleanly.
    await provider.syncForUser(null);
    expect(provider.activeUserId, isNull);
    expect(provider.totalCount, 6);
    expect(provider.completedCount, 0);

    // Fresh provider instance restores User A's exact records independently.
    final restarted = OpportunitiesProvider(now: DateTime(2026, 12, 31));
    await restarted.loadForUser('usr_a');
    expect(restarted.totalCount, 7);
    expect(restarted.opportunities.first.id, addedA.id);
    expect(restarted.contactFor(restarted.opportunities.first), 'Asha · 11111');
    expect(
      restarted.statusFor(restarted.opportunities.first),
      OpportunityRequestStatus.approved,
    );
    expect(restarted.isCompleted(sampleId), isTrue);

    // And restores User B's independent records.
    await restarted.loadForUser('usr_b');
    expect(restarted.totalCount, 7);
    expect(restarted.opportunities.first.id, addedB.id);
    expect(restarted.contactFor(restarted.opportunities.first), 'Ravi · 22222');
    expect(restarted.isCompleted(sampleId), isFalse);
  });

  test('recovers safely to defaults when user JSON storage is corrupted',
      () async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      OpportunitiesProvider.storageKeyForUser('usr_bad'): '{corrupt json',
    });

    final provider = OpportunitiesProvider();
    await provider.loadForUser('usr_bad');

    expect(provider.isLoaded, isTrue);
    expect(provider.totalCount, 6);
    expect(provider.completedCount, 0);
  });

  test('updateOpportunity edits existing record, validates, and persists',
      () async {
    final provider = OpportunitiesProvider(now: DateTime(2026, 12, 31));
    await provider.loadForUser('usr_edit');

    final original = provider.opportunities.first;
    final invalid = provider.updateOpportunity(
      id: original.id,
      title: 'No',
      phase: original.phase,
      location: original.location,
      participantContact: 'Asha · 123',
      notes: 'Notes',
    );
    expect(invalid, isNull);
    expect(provider.errorMessage, isNotNull);

    final missing = provider.updateOpportunity(
      id: 'missing_id',
      title: 'Valid title',
      phase: OpportunityPhase.action,
      location: 'Zone 1',
      participantContact: 'Asha · 123',
      notes: 'Notes',
    );
    expect(missing, isNull);
    expect(provider.errorMessage, contains('not found'));

    final updated = provider.updateOpportunity(
      id: original.id,
      title: 'Updated drain audit',
      phase: OpportunityPhase.action,
      location: 'Ward 9',
      participantContact: 'Priya · +91 90000 00000',
      notes: 'Bring headlamps.',
      requestStatus: OpportunityRequestStatus.closed,
      volunteersNeeded: 12,
    );
    expect(updated, isNotNull);
    expect(updated!.id, original.id);
    expect(updated.title, 'Updated drain audit');
    expect(provider.contactFor(updated), 'Priya · +91 90000 00000');
    expect(provider.statusFor(updated), OpportunityRequestStatus.closed);
    expect(provider.isCompleted(updated.id), isTrue);

    await provider.saveForCurrentUser();

    final restored = OpportunitiesProvider(now: DateTime(2026, 12, 31));
    await restored.loadForUser('usr_edit');
    final match = restored.opportunities.firstWhere((o) => o.id == original.id);
    expect(match.title, 'Updated drain audit');
    expect(restored.contactFor(match), 'Priya · +91 90000 00000');
    expect(restored.isCompleted(match.id), isTrue);
  });

  test('deleteOpportunity removes record, clears metadata, and persists',
      () async {
    final provider = OpportunitiesProvider(now: DateTime(2026, 12, 31));
    await provider.loadForUser('usr_del');

    final target = provider.opportunities.first;
    provider.toggleComplete(target.id, true);
    expect(provider.deleteOpportunity('does_not_exist'), isFalse);

    expect(provider.deleteOpportunity(target.id), isTrue);
    expect(provider.totalCount, 5);
    expect(provider.isCompleted(target.id), isFalse);
    await provider.saveForCurrentUser();

    final restored = OpportunitiesProvider(now: DateTime(2026, 12, 31));
    await restored.loadForUser('usr_del');
    expect(restored.totalCount, 5);
    expect(restored.opportunities.any((o) => o.id == target.id), isFalse);
  });

  test('sectionsFor groups into Urgent, Needed Today, Upcoming, and Completed '
      'with date-based sorting', () {
    Opportunity makeOpp(String id, String title, DateTime date) => Opportunity(
          id: id,
          title: title,
          summary: 'Summary',
          organization: 'Org',
          location: 'Zone',
          phase: OpportunityPhase.action,
          urgency: OpportunityUrgency.standard,
          scheduledDate: date,
          volunteersNeeded: 5,
          volunteersJoined: 0,
          requiredSkills: const ['Support'],
        );

    final ref = DateTime(2026, 12, 31, 12, 0);
    final provider = OpportunitiesProvider(
      now: ref,
      initialOpportunities: <Opportunity>[
        makeOpp('over_recent', 'Yesterday overdue', DateTime(2026, 12, 30, 9)),
        makeOpp('over_oldest', 'Oldest overdue', DateTime(2026, 12, 27, 9)),
        makeOpp('today_late', 'Today evening', DateTime(2026, 12, 31, 18)),
        makeOpp('today_early', 'Today morning', DateTime(2026, 12, 31, 8)),
        makeOpp('up_later', 'Next week', DateTime(2027, 1, 7, 9)),
        makeOpp('up_soon', 'Tomorrow', DateTime(2027, 1, 1, 9)),
        makeOpp('done_old', 'Done earlier', DateTime(2026, 12, 20, 9)),
        makeOpp('done_new', 'Done recently', DateTime(2026, 12, 29, 9)),
      ],
    );
    provider.toggleComplete('done_old', true);
    provider.toggleComplete('done_new', true);

    final sections = provider.sectionsFor(reference: ref);

    expect(
      sections.urgent.map((o) => o.id).toList(),
      ['over_oldest', 'over_recent'],
    );
    expect(
      sections.neededToday.map((o) => o.id).toList(),
      ['today_early', 'today_late'],
    );
    expect(
      sections.upcoming.map((o) => o.id).toList(),
      ['up_soon', 'up_later'],
    );
    expect(
      sections.completed.map((o) => o.id).toList(),
      ['done_new', 'done_old'],
    );
  });
}
