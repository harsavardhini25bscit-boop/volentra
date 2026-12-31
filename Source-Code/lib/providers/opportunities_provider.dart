import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/opportunity_model.dart';
import '../widgets/opportunity_card.dart';

/// State manager for Volentra volunteer opportunities, exposing validated
/// creation with guaranteed unique IDs, completion tracking, and per-item
/// contact/status metadata via [ChangeNotifier].
class OpportunitiesProvider extends ChangeNotifier {
  OpportunitiesProvider({
    List<Opportunity>? initialOpportunities,
    this.now,
  }) : _opportunities = List<Opportunity>.of(
          initialOpportunities ?? SampleOpportunities.all,
        );

  /// Optional clock override for deterministic date validation in tests.
  final DateTime? now;

  final List<Opportunity> _opportunities;
  final Set<String> _completedIds = <String>{};
  final Map<String, String> _contactOverrides = <String, String>{};
  final Map<String, OpportunityRequestStatus> _statusOverrides =
      <String, OpportunityRequestStatus>{};
  final Random _random = Random();

  int _idCounter = 0;
  String? _errorMessage;

  /// Unmodifiable list of current volunteer opportunities (newest first).
  List<Opportunity> get opportunities =>
      List<Opportunity>.unmodifiable(_opportunities);

  /// Total number of listed opportunities.
  int get totalCount => _opportunities.length;

  /// Number of opportunities in the [OpportunityPhase.action] phase.
  int get actionCount => _opportunities
      .where((opp) => opp.phase == OpportunityPhase.action)
      .length;

  /// Number of opportunities currently marked completed.
  int get completedCount => _completedIds.length;

  /// Latest validation error from [addOpportunity], if any.
  String? get errorMessage => _errorMessage;

  bool isCompleted(String opportunityId) =>
      _completedIds.contains(opportunityId);

  String contactFor(Opportunity opportunity) =>
      _contactOverrides[opportunity.id] ?? opportunity.organization;

  OpportunityRequestStatus statusFor(Opportunity opportunity) {
    if (_completedIds.contains(opportunity.id)) {
      return OpportunityRequestStatus.completed;
    }
    final override = _statusOverrides[opportunity.id];
    if (override != null) return override;
    if (opportunity.urgency == OpportunityUrgency.critical) {
      return OpportunityRequestStatus.assigned;
    }
    if (opportunity.phase == OpportunityPhase.readiness) {
      return OpportunityRequestStatus.pending;
    }
    return OpportunityRequestStatus.open;
  }

  DateTime get _today {
    final reference = now ?? DateTime.now();
    return DateTime(reference.year, reference.month, reference.day);
  }

  /// Validates fields, generates a unique ID, prepends the new [Opportunity],
  /// and notifies listeners.
  ///
  /// Returns the created [Opportunity] on success, or `null` with
  /// [errorMessage] populated if validation fails.
  Opportunity? addOpportunity({
    required String title,
    required OpportunityPhase phase,
    required String location,
    required String participantContact,
    required String notes,
    OpportunityRequestStatus requestStatus = OpportunityRequestStatus.open,
    int volunteersNeeded = 6,
    DateTime? neededByDate,
    OpportunityUrgency? urgency,
    Iterable<String> requiredSkills = const ['General support'],
  }) {
    final trimmedTitle = title.trim();
    final trimmedLocation = location.trim();
    final trimmedContact = participantContact.trim();
    final trimmedNotes = notes.trim();

    if (trimmedTitle.length < 3) {
      _setError('Title must be at least 3 characters.');
      return null;
    }
    if (trimmedLocation.isEmpty) {
      _setError('Location is required.');
      return null;
    }
    if (trimmedContact.isEmpty) {
      _setError('Participant contact is required.');
      return null;
    }
    if (trimmedNotes.isEmpty) {
      _setError('Notes are required.');
      return null;
    }
    if (volunteersNeeded < 1 || volunteersNeeded > 500) {
      _setError('Volunteers needed must be between 1 and 500.');
      return null;
    }

    final today = _today;
    final resolvedDate = neededByDate != null
        ? DateTime(neededByDate.year, neededByDate.month, neededByDate.day, 9)
        : DateTime(today.year, today.month, today.day + 1, 9);
    final normalizedDay = DateTime(
      resolvedDate.year,
      resolvedDate.month,
      resolvedDate.day,
    );
    if (normalizedDay.isBefore(today)) {
      _setError('Needed by date cannot be in the past.');
      return null;
    }

    final resolvedUrgency = urgency ??
        switch (phase) {
          OpportunityPhase.action => OpportunityUrgency.critical,
          OpportunityPhase.readiness => OpportunityUrgency.elevated,
          OpportunityPhase.prevention => OpportunityUrgency.standard,
        };

    final id = _generateUniqueId();
    final created = Opportunity(
      id: id,
      title: trimmedTitle,
      summary: trimmedNotes,
      organization: trimmedContact,
      location: trimmedLocation,
      phase: phase,
      urgency: resolvedUrgency,
      scheduledDate: resolvedDate,
      volunteersNeeded: volunteersNeeded,
      volunteersJoined: requestStatus == OpportunityRequestStatus.completed
          ? volunteersNeeded
          : 0,
      requiredSkills: requiredSkills,
    );

    _errorMessage = null;
    _opportunities.insert(0, created);
    _contactOverrides[id] = trimmedContact;
    _statusOverrides[id] = requestStatus;
    if (requestStatus == OpportunityRequestStatus.completed) {
      _completedIds.add(id);
    }
    notifyListeners();
    return created;
  }

  /// Updates the completion state of an opportunity by ID.
  void toggleCompleted(String opportunityId, bool completed) {
    final changed = completed
        ? _completedIds.add(opportunityId)
        : _completedIds.remove(opportunityId);
    if (changed) {
      notifyListeners();
    }
  }

  /// Clears the most recent validation error message.
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  String _generateUniqueId() {
    final existingIds = _opportunities.map((opp) => opp.id).toSet();
    while (true) {
      _idCounter++;
      final suffix = _random.nextInt(0xFFFF).toRadixString(16).padLeft(4, '0');
      final candidate =
          'opp_${DateTime.now().microsecondsSinceEpoch}_${_idCounter}_$suffix';
      if (!existingIds.contains(candidate)) {
        return candidate;
      }
    }
  }
}
