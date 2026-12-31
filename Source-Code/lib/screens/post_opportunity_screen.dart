import 'package:material_ui/material_ui.dart';

import '../models/opportunity_model.dart';
import '../theme/app-theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';

/// Screen for posting a new disaster-management volunteer [Opportunity] across
/// prevention, readiness, or action phases.
///
/// Returns the created [Opportunity] via `Navigator.pop(context, opportunity)`
/// when submitted.
class PostOpportunityScreen extends StatefulWidget {
  const PostOpportunityScreen({
    super.key,
    this.onCreated,
  });

  /// Optional callback invoked before popping with the newly created opportunity.
  final ValueChanged<Opportunity>? onCreated;

  @override
  State<PostOpportunityScreen> createState() => _PostOpportunityScreenState();
}

class _PostOpportunityScreenState extends State<PostOpportunityScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _summaryController = TextEditingController();
  final _organizationController = TextEditingController();
  final _locationController = TextEditingController();
  final _volunteersController = TextEditingController(text: '6');
  final _skillsController = TextEditingController();

  OpportunityPhase _phase = OpportunityPhase.readiness;
  OpportunityUrgency _urgency = OpportunityUrgency.standard;
  DateTime _targetDate = DateTime.now().add(const Duration(days: 2));

  @override
  void dispose() {
    _titleController.dispose();
    _summaryController.dispose();
    _organizationController.dispose();
    _locationController.dispose();
    _volunteersController.dispose();
    _skillsController.dispose();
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

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate.isBefore(now) ? now : _targetDate,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 3),
    );
    if (picked != null && mounted) {
      setState(() => _targetDate = picked);
    }
  }

  void _handleSubmit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final needed = int.tryParse(_volunteersController.text.trim()) ?? 1;
    final skills = _skillsController.text
        .split(',')
        .map((skill) => skill.trim())
        .where((skill) => skill.isNotEmpty)
        .toList(growable: false);

    final opportunity = Opportunity(
      id: 'opp_${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      summary: _summaryController.text.trim(),
      organization: _organizationController.text.trim(),
      location: _locationController.text.trim(),
      phase: _phase,
      urgency: _urgency,
      scheduledDate: DateTime(
        _targetDate.year,
        _targetDate.month,
        _targetDate.day,
        9,
      ),
      volunteersNeeded: needed,
      volunteersJoined: 0,
      requiredSkills: skills.isEmpty ? const ['General support'] : skills,
    );

    widget.onCreated?.call(opportunity);
    Navigator.of(context).pop(opportunity);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Post Opportunity'),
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
                      'Mobilize local volunteers',
                      style: textTheme.headlineSmall?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Publish a verified prevention, readiness, or action '
                      'task to the Volentra board.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Phase selector
                    Text(
                      'Disaster phase',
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

                    // Urgency chips
                    Text(
                      'Urgency level',
                      style: textTheme.labelLarge?.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: OpportunityUrgency.values
                          .map(
                            (urgency) => ChoiceChip(
                              label: Text(urgency.label),
                              selected: _urgency == urgency,
                              onSelected: (_) {
                                setState(() => _urgency = urgency);
                              },
                            ),
                          )
                          .toList(growable: false),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    AppTextField(
                      label: 'Opportunity title',
                      hint: 'e.g., Relief kit packing shift',
                      controller: _titleController,
                      prefixIcon: Icons.title_rounded,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if ((value?.trim() ?? '').length < 4) {
                          return 'Enter a title of at least 4 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    AppTextField(
                      label: 'Summary',
                      hint: 'Describe key duties and safety notes',
                      controller: _summaryController,
                      prefixIcon: Icons.notes_rounded,
                      textCapitalization: TextCapitalization.sentences,
                      maxLines: 3,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if ((value?.trim() ?? '').length < 10) {
                          return 'Provide a brief summary (10+ characters).';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    AppTextField(
                      label: 'Organization / Coordinator contact',
                      hint: 'e.g., Civic Hub · +91 98765 43210',
                      controller: _organizationController,
                      prefixIcon: Icons.contact_phone_outlined,
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) {
                        if ((value?.trim() ?? '').isEmpty) {
                          return 'Enter an organization or contact.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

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
                          return 'Enter a location for volunteers.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),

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
                          child: InkWell(
                            onTap: _pickDate,
                            borderRadius: AppRadii.borderMd,
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Target date',
                                prefixIcon: Icon(Icons.event_outlined),
                              ),
                              child: Text(
                                _formatDate(_targetDate),
                                style: textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurface,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    AppTextField(
                      label: 'Skills (comma-separated, optional)',
                      hint: 'First aid, Mapping, Crowd guidance',
                      controller: _skillsController,
                      prefixIcon: Icons.construction_outlined,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _handleSubmit(),
                    ),
                    const SizedBox(height: AppSpacing.xxl),

                    AppButton(
                      label: 'Publish opportunity',
                      icon: Icons.send_rounded,
                      onPressed: _handleSubmit,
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
