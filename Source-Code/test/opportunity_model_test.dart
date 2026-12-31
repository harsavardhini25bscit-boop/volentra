import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:rainwater_calculator/models/opportunity_model.dart';

void main() {
  test('provides six sample opportunities evenly across three phases', () {
    expect(SampleOpportunities.all, hasLength(6));
    expect(
      SampleOpportunities.byPhase(OpportunityPhase.prevention),
      hasLength(2),
    );
    expect(
      SampleOpportunities.byPhase(OpportunityPhase.readiness),
      hasLength(2),
    );
    expect(
      SampleOpportunities.byPhase(OpportunityPhase.action),
      hasLength(2),
    );
  });

  test('round-trips every sample opportunity through JSON cleanly', () {
    for (final opportunity in SampleOpportunities.all) {
      final encoded = jsonEncode(opportunity.toJson());
      final decoded = jsonDecode(encoded) as Map<String, dynamic>;
      final restored = Opportunity.fromJson(decoded);

      expect(restored, opportunity);
      expect(restored.hashCode, opportunity.hashCode);
    }
  });

  test('enforces deep immutability on list collections', () {
    final sample = SampleOpportunities.all.first;
    expect(
      () => sample.requiredSkills.add('Tamper'),
      throwsUnsupportedError,
    );
    expect(
      () => SampleOpportunities.all.add(sample),
      throwsUnsupportedError,
    );
  });

  test('computes spotsRemaining, isFull, and copyWith accurately', () {
    final base = SampleOpportunities.all.first;
    expect(base.spotsRemaining, base.volunteersNeeded - base.volunteersJoined);
    expect(base.isFull, isFalse);

    final full = base.copyWith(volunteersJoined: base.volunteersNeeded);
    expect(full.spotsRemaining, 0);
    expect(full.isFull, isTrue);
    expect(base.isFull, isFalse);
  });

  test('throws FormatException for invalid JSON or unknown enum values', () {
    expect(
      () => Opportunity.fromJson(<String, dynamic>{'id': 'only-id'}),
      throwsFormatException,
    );
    expect(
      () => OpportunityPhase.fromJson('unknown'),
      throwsFormatException,
    );
    expect(
      () => OpportunityUrgency.fromJson('extreme'),
      throwsFormatException,
    );
  });
}
