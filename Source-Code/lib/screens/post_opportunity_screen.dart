import 'package:material_ui/material_ui.dart';

import '../models/opportunity_model.dart';
import '../theme/app-theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/opportunity_card.dart';

/// Result returned by [PostOpportunityScreen] when the user saves an entry.
class PostedOpportunity {
  const PostedOpportunity({
    required this.opportunity,
    required this.participantContact,
    required this.requestStatus,
  });

  final Opportunity opportunity;
  final String participantContact;
  final OpportunityRequestStatus requestStatus;
}

/// Screen for creating a disaster-management volunteer opportunity with title,
/// phase, location, participant contact, request status, notes, and Save /
/// Cancel actions.
///
/// Returns a [PostedOpportunity] via `Navigator.pop(context, result)` on Save,
/// or pops with `null` on Cancel.
class PostOpportunityScreen extends StatefulWidget {
  const PostOpportunityScreen({
    super.key,
    this.onSave,
    this.onCancel,
    this.onDelete,
    this.now,
    this.initialOpportunity,
    this.initialParticipantContact,
    this.initialRequestStatus,
  });

  /// Optional callback invoked with the created or updated [PostedOpportunity]
  /// on Save.
  final ValueChanged<PostedOpportunity>? onSave;

  /// Optional override invoked when Cancel is tapped.
  final VoidCallback? onCancel;

  /// Optional callback invoked after confirming deletion in edit mode.
  final VoidCallback? onDelete;

  /// Optional clock override for deterministic default-date display/testing.
  final DateTime? now;

  /// When provided, opens the screen in edit mode with all fields prefilled.
  final Opportunity? initialOpportunity;

  /// Prefilled participant contact override used in edit mode.
  final String? initialParticipantContact;

  /// Prefilled request status used in edit mode.
  final OpportunityRequestStatus? initialRequestStatus;

  @override
  State<PostOpportunityScreen> createState() => _PostOpportunityScreenState();
}

class _PostOpportunityScreenState extends State<PostOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _contactController = TextEditingController();
  final _notesController = TextEditingController();
  final _volunteersController = TextEditingController(text: '6');

  OpportunityPhase _phase = OpportunityPhase.readiness;
  OpportunityRequestStatus _requestStatus = OpportunityRequestStatus.open;
  late DateTime _neededByDate;

  bool get _isEditing => widget.initialOpportunity != null;

  DateTime get _today {
    final reference = widget.now ?? DateTime.now();
    return DateTime(reference.year, reference.month, reference.day);
  }

  @override
  void initState() {
    super.initState();
    final existing = widget.initialOpportunity;
    if (existing != null) {
      final localDate = existing.scheduledDate.toLocal();
      _titleController.text = existing.title;
      _locationController.text = existing.location;
      _contactController.text =
          widget.initialParticipantContact ?? existing.organization;
      _notesController.text = existing.summary;
      _volunteersController.text = '${existing.volunteersNeeded}';
      _phase = existing.phase;
      _requestStatus =
          widget.initialRequestStatus ?? OpportunityRequestStatus.open;
      _neededByDate = DateTime(localDate.year, localDate.month, localDate.day);
    } else {
      final today = _today;
      _neededByDate = DateTime(today.year, today.month, today.day + 1);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _locationController.dispose();
    _contactController.dispose();
    _notesController.dispose();
    _volunteersController.dispose();
    super.dispose();
  }

  String _formatDate(DateTime dateTime) {
    const months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${dateTime.day} ${months[dateTime.month - 1]} ${dateTime.year}';
  }

  Future<void> _pickNeededByDate() async {
    final firstDate = _today;
    final lastDate = DateTime(firstDate.year + 3, firstDate.month, firstDate.day);
    final initialDate = _neededByDate.isBefore(firstDate)
        ? DateTime(firstDate.year, firstDate.month, firstDate.day + 1)
        : _neededByDate;

    final picked = await showDatePicker(
      context: context,
      helpText: 'Select needed by date',
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
      selectableDayPredicate: (date) {
        final day = DateTime(date.year, date.month, date.day);
        return !day.isBefore(firstDate);
      },
    );
    if (picked != null && mounted) {
      final normalized = DateTime(picked.year, picked.month, picked.day);
      if (!normalized.isBefore(firstDate)) {
        setState(() => _neededByDate = normalized);
      }
    }
  }

  void _handleCancel() {
    FocusScope.of(context).unfocus();
    if (widget.onCancel != null) {
      widget.onCancel!();
      return;
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _confirmDelete() async {
    final existing = widget.initialOpportunity;
    if (existing == null) return;
    final colors = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.delete_outline_rounded,
          color: colors.error,
          size: 28,
        ),
        title: const Text('Delete opportunity?'),
        content: Text(
          'Remove "${existing.title}" from your board? This action cannot be '
          'undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    widget.onDelete?.call();
    Navigator.of(context).pop();
  }

  void _handleSave() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final existing = widget.initialOpportunity;
    final contact = _contactController.text.trim();
    final notes = _notesController.text.trim();
    final needed = int.tryParse(_volunteersController.text.trim()) ?? 6;
    final urgency = switch (_phase) {
      OpportunityPhase.action => OpportunityUrgency.critical,
      OpportunityPhase.readiness => OpportunityUrgency.elevated,
      OpportunityPhase.prevention => OpportunityUrgency.standard,
    };

    final isDone = _requestStatus == OpportunityRequestStatus.completed ||
        _requestStatus == OpportunityRequestStatus.closed;
    final opportunity = Opportunity(
      id: existing?.id ?? 'opp_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      summary: notes,
      organization: contact,
      location: _locationController.text.trim(),
      phase: _phase,
      urgency: urgency,
      scheduledDate: DateTime(
        _neededByDate.year,
        _neededByDate.month,
        _neededByDate.day,
        9,
      ),
      volunteersNeeded: needed,
      volunteersJoined: isDone
          ? needed
          : (existing?.volunteersJoined ?? 0).clamp(0, needed),
      requiredSkills: existing?.requiredSkills ?? const ['General support'],
    );

    final result = PostedOpportunity(
      opportunity: opportunity,
      participantContact: contact,
      requestStatus: isDone ? OpportunityRequestStatus.closed : _requestStatus,
    );

    widget.onSave?.call(result);
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Opportunity' : 'Post Opportunity'),
        actions: [
          if (_isEditing && widget.onDelete != null) ...[
            IconButton(
              onPressed: _confirmDelete,
              tooltip: 'Delete opportunity',
              icon: Icon(Icons.delete_outline_rounded, color: colors.error),
            ),
            const SizedBox(width: AppSpacing.xs),
          ],
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppSpacing.screenPadding,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _isEditing
                          ? 'Edit volunteer opportunity'
                          : 'New volunteer opportunity',
                      style: textTheme.headlineSmall?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Add field details, contact information, and status to '
                      'coordinate your local response team.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Title
                    AppTextField(
                      label: 'Title',
                      hint: 'e.g., Relief kit packing shift',
                      controller: _titleController,
                      prefixIcon: Icons.title_rounded,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if ((value?.trim() ?? '').length < 3) {
                          return 'Enter a title of at least 3 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Phase selector
                    Text(
                      'Phase',
                      style: textTheme.labelLarge?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SegmentedButton<OpportunityPhase>(
                      segments: OpportunityPhase.values
                          .map(
                            (phase) => ButtonSegment<OpportunityPhase>(
                              value: phase,
                              label: Text(phase.label),
                            ),
                          )
                          .toList(growable: false),
                      selected: <OpportunityPhase>{_phase},
                      onSelectionChanged: (selection) {
                        if (selection.isNotEmpty) {
                          setState(() => _phase = selection.first);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      _phase.description,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Location
                    AppTextField(
                      label: 'Location',
                      hint: 'e.g., Ward 4 · Community Hall',
                      controller: _locationController,
                      prefixIcon: Icons.location_on_outlined,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if ((value?.trim() ?? '').isEmpty) {
                          return 'Enter a location.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Participant contact
                    AppTextField(
                      label: 'Participant contact',
                      hint: 'e.g., Meera Nair · +91 98765 43210',
                      controller: _contactController,
                      prefixIcon: Icons.contact_phone_outlined,
                      textInputAction: TextInputAction.next,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if ((value?.trim() ?? '').isEmpty) {
                          return 'Enter participant contact details.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Request status
                    DropdownButtonFormField<OpportunityRequestStatus>(
                      initialValue: _requestStatus,
                      decoration: const InputDecoration(
                        labelText: 'Request status',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      items: OpportunityRequestStatus.values
                          .map(
                            (status) => DropdownMenuItem<
                                OpportunityRequestStatus>(
                              value: status,
                              child: Text(status.label),
                            ),
                          )
                          .toList(growable: false),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _requestStatus = value);
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Volunteers needed + Target date
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: AppTextField(
                            label: 'Volunteers needed',
                            hint: '6',
                            controller: _volunteersController,
                            prefixIcon: Icons.groups_outlined,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (value) {
                              final parsed = int.tryParse(value?.trim() ?? '');
                              if (parsed == null || parsed < 1 || parsed > 500) {
                                return 'Enter 1–500.';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Semantics(
                            button: true,
                            label:
                                'Needed by date, ${_formatDate(_neededByDate)}',
                            child: InkWell(
                              onTap: _pickNeededByDate,
                              borderRadius: AppRadii.borderMd,
                              child: InputDecorator(
                                decoration: const InputDecoration(
                                  labelText: 'Needed by date',
                                  helperText: 'Past dates disabled',
                                  prefixIcon: Icon(Icons.event_outlined),
                                ),
                                child: Text(
                                  _formatDate(_neededByDate),
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurface,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Notes
                    AppTextField(
                      label: 'Notes',
                      hint: 'Add task notes, equipment needed, or safety details',
                      controller: _notesController,
                      prefixIcon: Icons.notes_rounded,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 4,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if ((value?.trim() ?? '').isEmpty) {
                          return 'Add brief notes for participants.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    // Save & Cancel buttons
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth >= 420) {
                          return Row(
                            children: [
                              Expanded(
                                child: AppButton(
                                  label: 'Cancel',
                                  variant: AppButtonVariant.outlined,
                                  onPressed: _handleCancel,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: AppButton(
                                  label: _isEditing ? 'Save changes' : 'Save',
                                  icon: Icons.check_rounded,
                                  onPressed: _handleSave,
                                ),
                              ),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AppButton(
                              label: _isEditing ? 'Save changes' : 'Save',
                              icon: Icons.check_rounded,
                              onPressed: _handleSave,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            AppButton(
                              label: 'Cancel',
                              variant: AppButtonVariant.outlined,
                              onPressed: _handleCancel,
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
