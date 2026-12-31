import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/opportunity_model.dart';
import '../utils/date_helpers.dart';
import '../widgets/opportunity_card.dart';

/// Grouped and date-sorted opportunity lists displayed on the Volentra board.
typedef OpportunityBoardSections = ({
  List<Opportunity> urgent,
  List<Opportunity> neededToday,
  List<Opportunity> upcoming,
  List<Opportunity> completed,
});

/// State manager for Volentra volunteer opportunities, exposing validated
/// creation with guaranteed unique IDs, completion tracking, per-item
/// contact/status metadata, and user-specific JSON persistence via
/// [SharedPreferences].
class OpportunitiesProvider extends ChangeNotifier {
  OpportunitiesProvider({
    List<Opportunity>? initialOpportunities,
    this.now,
    this._preferences,
  })  : _defaultOpportunities = List<Opportunity>.unmodifiable(
          initialOpportunities ?? SampleOpportunities.all,
        ),
        _opportunities = List<Opportunity>.of(
          initialOpportunities ?? SampleOpportunities.all,
        );

  /// Key prefix isolating persisted opportunity records per authenticated user.
  static const String storageKeyPrefix = 'volentra_opportunities_v1_';

  /// Returns the unique [SharedPreferences] key for [userId].
  static String storageKeyForUser(String userId) => '$storageKeyPrefix$userId';

  /// Optional clock override for deterministic date validation in tests.
  final DateTime? now;

  final List<Opportunity> _defaultOpportunities;
  final List<Opportunity> _opportunities;
  final Set<String> _completedIds = <String>{};
  final Map<String, String> _contactOverrides = <String, String>{};
  final Map<String, OpportunityRequestStatus> _statusOverrides =
      <String, OpportunityRequestStatus>{};
  final Random _random = Random();

  SharedPreferences? _preferences;
  String? _activeUserId;
  bool _isLoaded = false;
  int _syncToken = 0;
  int _idCounter = 0;
  String? _errorMessage;
  bool _disposed = false;

  /// Currently loaded user ID, or `null` when signed out.
  String? get activeUserId => _activeUserId;

  /// Whether the active user's persisted records have finished loading.
  bool get isLoaded => _isLoaded;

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

  /// Organizes opportunities into **Urgent** (overdue), **Needed Today**,
  /// **Upcoming**, and **Completed** sections with deterministic date-based
  /// sorting:
  /// * `urgent`: oldest due date first (most overdue at the top).
  /// * `neededToday`: earliest scheduled timestamp first.
  /// * `upcoming`: soonest due date first.
  /// * `completed`: most recently scheduled date first.
  OpportunityBoardSections sectionsFor({DateTime? reference}) {
    final ref = reference ?? now ?? DateTime.now();
    final urgent = <Opportunity>[];
    final neededToday = <Opportunity>[];
    final upcoming = <Opportunity>[];
    final completed = <Opportunity>[];

    for (final opportunity in _opportunities) {
      if (_completedIds.contains(opportunity.id)) {
        completed.add(opportunity);
      } else if (DateHelpers.isOverdue(
        opportunity.scheduledDate,
        reference: ref,
      )) {
        urgent.add(opportunity);
      } else if (DateHelpers.isDueToday(
        opportunity.scheduledDate,
        reference: ref,
      )) {
        neededToday.add(opportunity);
      } else {
        upcoming.add(opportunity);
      }
    }

    int byDateAsc(Opportunity a, Opportunity b) {
      final dateCmp = a.scheduledDate.compareTo(b.scheduledDate);
      return dateCmp != 0 ? dateCmp : a.title.compareTo(b.title);
    }

    int byDateDesc(Opportunity a, Opportunity b) {
      final dateCmp = b.scheduledDate.compareTo(a.scheduledDate);
      return dateCmp != 0 ? dateCmp : a.title.compareTo(b.title);
    }

    urgent.sort(byDateAsc);
    neededToday.sort(byDateAsc);
    upcoming.sort(byDateAsc);
    completed.sort(byDateDesc);

    return (
      urgent: List<Opportunity>.unmodifiable(urgent),
      neededToday: List<Opportunity>.unmodifiable(neededToday),
      upcoming: List<Opportunity>.unmodifiable(upcoming),
      completed: List<Opportunity>.unmodifiable(completed),
    );
  }

  /// Latest validation error from [addOpportunity], if any.
  String? get errorMessage => _errorMessage;

  bool isCompleted(String opportunityId) =>
      _completedIds.contains(opportunityId);

  String contactFor(Opportunity opportunity) =>
      _contactOverrides[opportunity.id] ?? opportunity.organization;

  OpportunityRequestStatus statusFor(Opportunity opportunity) {
    if (_completedIds.contains(opportunity.id)) {
      return OpportunityRequestStatus.closed;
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

  Future<SharedPreferences> _getPrefs() async {
    return _preferences ??= await SharedPreferences.getInstance();
  }

  /// Synchronizes loaded records whenever the authenticated user changes.
  ///
  /// Safe to call from `ChangeNotifierProxyProvider.update` because it never
  /// invokes [notifyListeners] synchronously.
  Future<void> syncForUser(String? userId) async {
    final normalizedId =
        (userId != null && userId.trim().isNotEmpty) ? userId.trim() : null;
    if (_activeUserId == normalizedId && _isLoaded) return;

    final token = ++_syncToken;
    _activeUserId = normalizedId;
    _isLoaded = false;

    if (normalizedId == null) {
      await Future<void>.microtask(() {});
      if (_disposed || token != _syncToken) return;
      _resetToDefaults();
      _isLoaded = true;
      _safeNotify();
      return;
    }

    try {
      final prefs = await _getPrefs();
      if (_disposed || token != _syncToken) return;
      _restoreFromPrefs(prefs, normalizedId);
    } catch (_) {
      if (_disposed || token != _syncToken) return;
      _resetToDefaults();
    } finally {
      if (!_disposed && token == _syncToken) {
        _isLoaded = true;
        _safeNotify();
      }
    }
  }

  /// Explicitly loads persisted JSON records for [userId].
  Future<void> loadForUser(String userId) => syncForUser(userId);

  /// Re-reads persisted JSON records for the active user (used by
  /// pull-to-refresh). When no user is signed in, simply notifies listeners.
  Future<void> refresh() async {
    final userId = _activeUserId;
    if (userId == null) {
      _safeNotify();
      return;
    }
    try {
      final prefs = await _getPrefs();
      if (_disposed) return;
      _restoreFromPrefs(prefs, userId);
    } catch (_) {
      // Keep current in-memory state on transient read failure.
    } finally {
      _isLoaded = true;
      _safeNotify();
    }
  }

  /// Persists the active user's current records as JSON in [SharedPreferences].
  ///
  /// No-op when no user is currently signed in.
  Future<void> saveForCurrentUser() async {
    final userId = _activeUserId;
    if (userId == null) return;
    final prefs = await _getPrefs();
    final payload = <String, dynamic>{
      'opportunities': _opportunities
          .map((opportunity) => opportunity.toJson())
          .toList(growable: false),
      'completedIds': _completedIds.toList(growable: false),
      'contactOverrides': Map<String, String>.from(_contactOverrides),
      'statusOverrides': _statusOverrides.map(
        (key, status) => MapEntry<String, String>(key, status.name),
      ),
    };
    await prefs.setString(storageKeyForUser(userId), jsonEncode(payload));
  }

  /// Validates fields, generates a unique ID, prepends the new [Opportunity],
  /// persists the active user's JSON record if signed in, and notifies listeners.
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
    final validated = _validateOpportunityInput(
      title: title,
      location: location,
      participantContact: participantContact,
      notes: notes,
      volunteersNeeded: volunteersNeeded,
      neededByDate: neededByDate,
      allowPastDate: false,
    );
    if (validated == null) return null;

    final resolvedUrgency = urgency ??
        switch (phase) {
          OpportunityPhase.action => OpportunityUrgency.critical,
          OpportunityPhase.readiness => OpportunityUrgency.elevated,
          OpportunityPhase.prevention => OpportunityUrgency.standard,
        };

    final id = _generateUniqueId();
    final isDone = requestStatus == OpportunityRequestStatus.completed ||
        requestStatus == OpportunityRequestStatus.closed;
    final created = Opportunity(
      id: id,
      title: validated.title,
      summary: validated.notes,
      organization: validated.contact,
      location: validated.location,
      phase: phase,
      urgency: resolvedUrgency,
      scheduledDate: validated.neededByDate,
      volunteersNeeded: volunteersNeeded,
      volunteersJoined: isDone ? volunteersNeeded : 0,
      requiredSkills: requiredSkills,
    );

    _errorMessage = null;
    _opportunities.insert(0, created);
    _contactOverrides[id] = validated.contact;
    _statusOverrides[id] =
        isDone ? OpportunityRequestStatus.closed : requestStatus;
    if (isDone) {
      _completedIds.add(id);
    }
    unawaited(saveForCurrentUser());
    _safeNotify();
    return created;
  }

  /// Updates an existing opportunity by [id], preserving its unique ID,
  /// validating fields, persisting for the active user, and notifying listeners.
  ///
  /// Returns the updated [Opportunity] on success, or `null` with
  /// [errorMessage] populated if validation fails or [id] is not found.
  Opportunity? updateOpportunity({
    required String id,
    required String title,
    required OpportunityPhase phase,
    required String location,
    required String participantContact,
    required String notes,
    OpportunityRequestStatus requestStatus = OpportunityRequestStatus.open,
    int volunteersNeeded = 6,
    DateTime? neededByDate,
    OpportunityUrgency? urgency,
    Iterable<String>? requiredSkills,
  }) {
    final index = _opportunities.indexWhere((opp) => opp.id == id);
    if (index == -1) {
      _setError('Opportunity not found.');
      return null;
    }

    final existing = _opportunities[index];
    final existingLocal = existing.scheduledDate.toLocal();
    final existingDay = DateTime(
      existingLocal.year,
      existingLocal.month,
      existingLocal.day,
    );
    final candidateDay = neededByDate != null
        ? DateTime(neededByDate.year, neededByDate.month, neededByDate.day)
        : existingDay;

    final validated = _validateOpportunityInput(
      title: title,
      location: location,
      participantContact: participantContact,
      notes: notes,
      volunteersNeeded: volunteersNeeded,
      neededByDate: neededByDate ?? existing.scheduledDate,
      allowPastDate: candidateDay == existingDay,
    );
    if (validated == null) return null;

    final resolvedUrgency = urgency ??
        switch (phase) {
          OpportunityPhase.action => OpportunityUrgency.critical,
          OpportunityPhase.readiness => OpportunityUrgency.elevated,
          OpportunityPhase.prevention => OpportunityUrgency.standard,
        };

    final isDone = requestStatus == OpportunityRequestStatus.completed ||
        requestStatus == OpportunityRequestStatus.closed;
    final updated = existing.copyWith(
      title: validated.title,
      summary: validated.notes,
      organization: validated.contact,
      location: validated.location,
      phase: phase,
      urgency: resolvedUrgency,
      scheduledDate: validated.neededByDate,
      volunteersNeeded: volunteersNeeded,
      volunteersJoined: isDone
          ? volunteersNeeded
          : existing.volunteersJoined.clamp(0, volunteersNeeded),
      requiredSkills: requiredSkills ?? existing.requiredSkills,
    );

    _errorMessage = null;
    _opportunities[index] = updated;
    _contactOverrides[id] = validated.contact;
    _statusOverrides[id] =
        isDone ? OpportunityRequestStatus.closed : requestStatus;
    if (isDone) {
      _completedIds.add(id);
    } else {
      _completedIds.remove(id);
    }
    unawaited(saveForCurrentUser());
    _safeNotify();
    return updated;
  }

  /// Deletes an opportunity and all associated local metadata by [opportunityId].
  ///
  /// Returns `true` when an entry was removed and persisted.
  bool deleteOpportunity(String opportunityId) {
    final index = _opportunities.indexWhere((opp) => opp.id == opportunityId);
    if (index == -1) return false;

    _opportunities.removeAt(index);
    _completedIds.remove(opportunityId);
    _contactOverrides.remove(opportunityId);
    _statusOverrides.remove(opportunityId);
    unawaited(saveForCurrentUser());
    _safeNotify();
    return true;
  }

  ({
    String title,
    String location,
    String contact,
    String notes,
    DateTime neededByDate,
  })? _validateOpportunityInput({
    required String title,
    required String location,
    required String participantContact,
    required String notes,
    required int volunteersNeeded,
    required DateTime? neededByDate,
    required bool allowPastDate,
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
    if (!allowPastDate && normalizedDay.isBefore(today)) {
      _setError('Needed by date cannot be in the past.');
      return null;
    }

    return (
      title: trimmedTitle,
      location: trimmedLocation,
      contact: trimmedContact,
      notes: trimmedNotes,
      neededByDate: resolvedDate,
    );
  }

  /// Toggles an opportunity's completion state and automatically updates its
  /// request status between [OpportunityRequestStatus.closed] (completed) and
  /// [OpportunityRequestStatus.open] (reopened), persisting for the active user.
  void toggleComplete(String opportunityId, [bool? completed]) {
    final targetCompleted = completed ?? !_completedIds.contains(opportunityId);
    final previousStatus = _statusOverrides[opportunityId];
    final nextStatus = targetCompleted
        ? OpportunityRequestStatus.closed
        : OpportunityRequestStatus.open;

    final completionChanged = targetCompleted
        ? _completedIds.add(opportunityId)
        : _completedIds.remove(opportunityId);
    _statusOverrides[opportunityId] = nextStatus;

    if (completionChanged || previousStatus != nextStatus) {
      unawaited(saveForCurrentUser());
      _safeNotify();
    }
  }

  /// Backwards-compatible alias for [toggleComplete].
  void toggleCompleted(String opportunityId, bool completed) =>
      toggleComplete(opportunityId, completed);

  /// Clears the most recent validation error message.
  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    _safeNotify();
  }

  void _resetToDefaults() {
    _opportunities
      ..clear()
      ..addAll(_defaultOpportunities);
    _completedIds.clear();
    _contactOverrides.clear();
    _statusOverrides.clear();
    _errorMessage = null;
  }

  void _restoreFromPrefs(SharedPreferences prefs, String userId) {
    final raw = prefs.getString(storageKeyForUser(userId));
    if (raw == null || raw.isEmpty) {
      _resetToDefaults();
      return;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        _resetToDefaults();
        return;
      }

      final oppListRaw = decoded['opportunities'];
      if (oppListRaw is! List) {
        _resetToDefaults();
        return;
      }

      final restoredOpportunities = <Opportunity>[];
      for (final item in oppListRaw) {
        if (item is Map<String, dynamic>) {
          restoredOpportunities.add(Opportunity.fromJson(item));
        }
      }

      final completedRaw = decoded['completedIds'];
      final restoredCompleted = <String>{};
      if (completedRaw is List) {
        for (final id in completedRaw) {
          if (id is String) restoredCompleted.add(id);
        }
      }

      final contactsRaw = decoded['contactOverrides'];
      final restoredContacts = <String, String>{};
      if (contactsRaw is Map) {
        for (final entry in contactsRaw.entries) {
          if (entry.key is String && entry.value is String) {
            restoredContacts[entry.key as String] = entry.value as String;
          }
        }
      }

      final statusesRaw = decoded['statusOverrides'];
      final restoredStatuses = <String, OpportunityRequestStatus>{};
      if (statusesRaw is Map) {
        for (final entry in statusesRaw.entries) {
          if (entry.key is String && entry.value is String) {
            final parsed = _parseRequestStatus(entry.value as String);
            if (parsed != null) {
              restoredStatuses[entry.key as String] = parsed;
            }
          }
        }
      }

      _opportunities
        ..clear()
        ..addAll(restoredOpportunities);
      _completedIds
        ..clear()
        ..addAll(restoredCompleted);
      _contactOverrides
        ..clear()
        ..addAll(restoredContacts);
      _statusOverrides
        ..clear()
        ..addAll(restoredStatuses);
      _errorMessage = null;
    } catch (_) {
      _resetToDefaults();
    }
  }

  OpportunityRequestStatus? _parseRequestStatus(String value) {
    final normalized = value.trim().toLowerCase();
    for (final status in OpportunityRequestStatus.values) {
      if (status.name == normalized) return status;
    }
    return null;
  }

  void _setError(String message) {
    _errorMessage = message;
    _safeNotify();
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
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

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
