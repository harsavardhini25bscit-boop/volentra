import 'package:flutter/foundation.dart';

/// Lifecycle phase of a disaster-management volunteer opportunity.
enum OpportunityPhase {
  prevention('Prevention', 'Reduce hazards before emergencies occur.'),
  readiness('Readiness', 'Prepare supplies, drills, and response teams.'),
  action('Action', 'Deliver immediate relief during active incidents.');

  const OpportunityPhase(this.label, this.description);

  final String label;
  final String description;

  String toJson() => name;

  static OpportunityPhase fromJson(String value) {
    final normalized = value.trim().toLowerCase();
    for (final phase in OpportunityPhase.values) {
      if (phase.name == normalized) return phase;
    }
    throw FormatException('Unknown OpportunityPhase: "$value".');
  }
}

/// Priority level indicating how quickly volunteers are needed.
enum OpportunityUrgency {
  standard('Standard'),
  elevated('Elevated'),
  critical('Critical');

  const OpportunityUrgency(this.label);

  final String label;

  String toJson() => name;

  static OpportunityUrgency fromJson(String value) {
    final normalized = value.trim().toLowerCase();
    for (final urgency in OpportunityUrgency.values) {
      if (urgency.name == normalized) return urgency;
    }
    throw FormatException('Unknown OpportunityUrgency: "$value".');
  }
}

/// Immutable disaster-management volunteer opportunity with strict JSON
/// serialization.
@immutable
class Opportunity {
  Opportunity({
    required this.id,
    required this.title,
    required this.summary,
    required this.organization,
    required this.location,
    required this.phase,
    required this.urgency,
    required DateTime scheduledDate,
    required this.volunteersNeeded,
    required this.volunteersJoined,
    required Iterable<String> requiredSkills,
    this.isVerified = true,
  })  : scheduledDate = scheduledDate.toUtc(),
        requiredSkills = List<String>.unmodifiable(requiredSkills);

  final String id;
  final String title;
  final String summary;
  final String organization;
  final String location;
  final OpportunityPhase phase;
  final OpportunityUrgency urgency;
  final DateTime scheduledDate;
  final int volunteersNeeded;
  final int volunteersJoined;
  final List<String> requiredSkills;
  final bool isVerified;

  int get spotsRemaining =>
      (volunteersNeeded - volunteersJoined).clamp(0, volunteersNeeded);

  bool get isFull => volunteersJoined >= volunteersNeeded;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'summary': summary,
      'organization': organization,
      'location': location,
      'phase': phase.toJson(),
      'urgency': urgency.toJson(),
      'scheduledDate': scheduledDate.toUtc().toIso8601String(),
      'volunteersNeeded': volunteersNeeded,
      'volunteersJoined': volunteersJoined,
      'requiredSkills': List<String>.from(requiredSkills),
      'isVerified': isVerified,
    };
  }

  factory Opportunity.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final summary = json['summary'];
    final organization = json['organization'];
    final location = json['location'];
    final phaseRaw = json['phase'];
    final urgencyRaw = json['urgency'];
    final dateRaw = json['scheduledDate'];
    final needed = json['volunteersNeeded'];
    final joined = json['volunteersJoined'];
    final skillsRaw = json['requiredSkills'];
    final verified = json['isVerified'];

    if (id is! String ||
        title is! String ||
        summary is! String ||
        organization is! String ||
        location is! String ||
        phaseRaw is! String ||
        urgencyRaw is! String ||
        dateRaw is! String ||
        needed is! int ||
        joined is! int ||
        skillsRaw is! List) {
      throw const FormatException('Invalid Opportunity JSON payload.');
    }

    final skills = <String>[];
    for (final entry in skillsRaw) {
      if (entry is! String) {
        throw const FormatException('requiredSkills entries must be strings.');
      }
      skills.add(entry);
    }

    return Opportunity(
      id: id,
      title: title,
      summary: summary,
      organization: organization,
      location: location,
      phase: OpportunityPhase.fromJson(phaseRaw),
      urgency: OpportunityUrgency.fromJson(urgencyRaw),
      scheduledDate: DateTime.parse(dateRaw),
      volunteersNeeded: needed,
      volunteersJoined: joined,
      requiredSkills: skills,
      isVerified: verified is bool ? verified : true,
    );
  }

  Opportunity copyWith({
    String? id,
    String? title,
    String? summary,
    String? organization,
    String? location,
    OpportunityPhase? phase,
    OpportunityUrgency? urgency,
    DateTime? scheduledDate,
    int? volunteersNeeded,
    int? volunteersJoined,
    Iterable<String>? requiredSkills,
    bool? isVerified,
  }) {
    return Opportunity(
      id: id ?? this.id,
      title: title ?? this.title,
      summary: summary ?? this.summary,
      organization: organization ?? this.organization,
      location: location ?? this.location,
      phase: phase ?? this.phase,
      urgency: urgency ?? this.urgency,
      scheduledDate: scheduledDate ?? this.scheduledDate,
      volunteersNeeded: volunteersNeeded ?? this.volunteersNeeded,
      volunteersJoined: volunteersJoined ?? this.volunteersJoined,
      requiredSkills: requiredSkills ?? this.requiredSkills,
      isVerified: isVerified ?? this.isVerified,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Opportunity &&
        other.id == id &&
        other.title == title &&
        other.summary == summary &&
        other.organization == organization &&
        other.location == location &&
        other.phase == phase &&
        other.urgency == urgency &&
        other.scheduledDate == scheduledDate &&
        other.volunteersNeeded == volunteersNeeded &&
        other.volunteersJoined == volunteersJoined &&
        listEquals(other.requiredSkills, requiredSkills) &&
        other.isVerified == isVerified;
  }

  @override
  int get hashCode => Object.hash(
        id,
        title,
        summary,
        organization,
        location,
        phase,
        urgency,
        scheduledDate,
        volunteersNeeded,
        volunteersJoined,
        Object.hashAll(requiredSkills),
        isVerified,
      );
}

/// Curated sample disaster-management volunteer opportunities spanning the
/// prevention, readiness, and action phases.
abstract final class SampleOpportunities {
  static final List<Opportunity> all = List<Opportunity>.unmodifiable(
    <Opportunity>[
      // Prevention (2)
      Opportunity(
        id: 'opp_prev_01',
        title: 'Stormwater Drain Mapping & Risk Audit',
        summary:
            'Walk low-lying street corridors to photograph blocked culverts '
            'and tag flood-prone drainage points before peak monsoon rains.',
        organization: 'Municipal Resilience Unit',
        location: 'Ward 4 · Old Market Basin',
        phase: OpportunityPhase.prevention,
        urgency: OpportunityUrgency.standard,
        scheduledDate: DateTime.utc(2027, 1, 4, 8, 30),
        volunteersNeeded: 10,
        volunteersJoined: 6,
        requiredSkills: const ['Mobile mapping', 'Field observation'],
      ),
      Opportunity(
        id: 'opp_prev_02',
        title: 'Community Fire-Safety & Electrical Check',
        summary:
            'Assist certified inspectors with corridor clearance checks, '
            'extinguisher expiry audits, and household evacuation flyers.',
        organization: 'Civic Safety Coalition',
        location: 'East Housing Cluster · Block C',
        phase: OpportunityPhase.prevention,
        urgency: OpportunityUrgency.elevated,
        scheduledDate: DateTime.utc(2027, 1, 6, 10, 0),
        volunteersNeeded: 8,
        volunteersJoined: 3,
        requiredSkills: const ['Checklist auditing', 'Public outreach'],
      ),

      // Readiness (2)
      Opportunity(
        id: 'opp_read_01',
        title: 'Emergency Shelter Kit Pre-Positioning',
        summary:
            'Pack and label solar lanterns, water-purification tablets, hygiene '
            'pouches, and first-aid kits into rapid-deploy shelter crates.',
        organization: 'Metro Relief Network',
        location: 'North Community Hall Depot',
        phase: OpportunityPhase.readiness,
        urgency: OpportunityUrgency.elevated,
        scheduledDate: DateTime.utc(2027, 1, 3, 9, 0),
        volunteersNeeded: 12,
        volunteersJoined: 7,
        requiredSkills: const ['Inventory sorting', 'Light lifting'],
      ),
      Opportunity(
        id: 'opp_read_02',
        title: 'Neighborhood Radio & Alert Drill',
        summary:
            'Test two-way emergency radio relays, verify SMS alert coverage, '
            'and rehearse escalation handoffs with ward team leads.',
        organization: 'District Response Corps',
        location: 'Civic Hub · Zone 2',
        phase: OpportunityPhase.readiness,
        urgency: OpportunityUrgency.standard,
        scheduledDate: DateTime.utc(2027, 1, 5, 16, 0),
        volunteersNeeded: 6,
        volunteersJoined: 4,
        requiredSkills: const ['Radio etiquette', 'Shift coordination'],
      ),

      // Action (2)
      Opportunity(
        id: 'opp_act_01',
        title: 'Mobile Drinking Water Distribution',
        summary:
            'Operate safe-water refill stations, track tanker turnaround '
            'times, and prioritize elderly and infant households.',
        organization: 'Rapid Civic Aid',
        location: 'Riverside Relief Camp',
        phase: OpportunityPhase.action,
        urgency: OpportunityUrgency.critical,
        scheduledDate: DateTime.utc(2026, 12, 31, 15, 30),
        volunteersNeeded: 14,
        volunteersJoined: 11,
        requiredSkills: const ['Crowd guidance', 'Hydration logistics'],
      ),
      Opportunity(
        id: 'opp_act_02',
        title: 'Medical Triage Intake & Family Check-In',
        summary:
            'Support licensed medics with intake logs, shelter bed assignments, '
            'and reuniting displaced residents with registered family members.',
        organization: 'Volentra Field Medics',
        location: 'South Sports Complex Shelter',
        phase: OpportunityPhase.action,
        urgency: OpportunityUrgency.critical,
        scheduledDate: DateTime.utc(2026, 12, 31, 17, 0),
        volunteersNeeded: 8,
        volunteersJoined: 5,
        requiredSkills: const ['Calm communication', 'Digital intake'],
      ),
    ],
  );

  /// Returns sample opportunities filtered to a single [phase].
  static List<Opportunity> byPhase(OpportunityPhase phase) {
    return List<Opportunity>.unmodifiable(
      all.where((opportunity) => opportunity.phase == phase),
    );
  }
}
