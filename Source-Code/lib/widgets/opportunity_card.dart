import 'package:material_ui/material_ui.dart';

import '../models/opportunity_model.dart';
import '../theme/app-theme.dart';
import '../utils/date_helpers.dart';

/// Request workflow state displayed on an [OpportunityCard].
enum OpportunityRequestStatus {
  open('Open'),
  pending('Pending'),
  approved('Approved'),
  assigned('Assigned'),
  completed('Completed'),
  closed('Closed');

  const OpportunityRequestStatus(this.label);

  final String label;
}

/// Reusable Material 3 card displaying a disaster-management [Opportunity]'s
/// title, completion toggle, phase badge, request status, participant contact,
/// and target date / volunteer target data.
class OpportunityCard extends StatelessWidget {
  const OpportunityCard({
    super.key,
    required this.opportunity,
    this.isCompleted = false,
    this.onToggleCompleted,
    this.requestStatus,
    this.participantContact,
    this.targetDate,
    this.now,
    this.onTap,
    this.onEdit,
    this.onDelete,
  });

  /// Core opportunity model supplying title, phase, summary, and target counts.
  final Opportunity opportunity;

  /// Whether this opportunity is currently marked completed.
  final bool isCompleted;

  /// Invoked when the user toggles completion status.
  final ValueChanged<bool>? onToggleCompleted;

  /// Explicit request status override. Defaults to
  /// [OpportunityRequestStatus.closed] when [isCompleted] is `true`,
  /// otherwise [OpportunityRequestStatus.open].
  final OpportunityRequestStatus? requestStatus;

  /// Lead participant or coordinator contact text (e.g., phone or email).
  /// Falls back to [Opportunity.organization] when omitted.
  final String? participantContact;

  /// Optional target date override; defaults to [Opportunity.scheduledDate].
  final DateTime? targetDate;

  /// Optional reference clock override for deterministic urgency calculations.
  final DateTime? now;

  /// Optional callback invoked when the card body is tapped.
  final VoidCallback? onTap;

  /// Optional callback invoked when the edit action is tapped.
  final VoidCallback? onEdit;

  /// Optional callback invoked when the delete action is tapped.
  final VoidCallback? onDelete;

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
    final local = dateTime.toLocal();
    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final semantic = VolentraSemanticColors.of(context);

    final effectiveStatus = requestStatus ??
        (isCompleted
            ? OpportunityRequestStatus.closed
            : OpportunityRequestStatus.open);
    final effectiveContact =
        (participantContact != null && participantContact!.trim().isNotEmpty)
            ? participantContact!.trim()
            : opportunity.organization;
    final effectiveTargetDate = targetDate ?? opportunity.scheduledDate;
    final referenceNow = now ?? DateTime.now();
    final isOverdue = !isCompleted &&
        DateHelpers.isOverdue(effectiveTargetDate, reference: referenceNow);
    final isDueToday = !isCompleted &&
        DateHelpers.isDueToday(effectiveTargetDate, reference: referenceNow);
    final dueLabel = isCompleted
        ? 'Completed'
        : DateHelpers.formatDueLabel(
            effectiveTargetDate,
            reference: referenceNow,
          );

    final Color cardBorderColor = isCompleted
        ? semantic.success
        : isOverdue
            ? semantic.critical
            : isDueToday
                ? semantic.warning
                : colors.outlineVariant;
    final double cardBorderWidth =
        isOverdue ? 1.8 : (isDueToday || isCompleted ? 1.4 : 1.0);
    final Color? cardBackgroundColor = isCompleted
        ? Color.alphaBlend(
            semantic.success.withValues(alpha: 0.06),
            colors.surfaceContainerLowest,
          )
        : isOverdue
            ? Color.alphaBlend(
                semantic.critical.withValues(alpha: 0.04),
                colors.surfaceContainerLowest,
              )
            : isDueToday
                ? Color.alphaBlend(
                    semantic.warning.withValues(alpha: 0.05),
                    colors.surfaceContainerLowest,
                  )
                : null;
    final Color dueValueColor = isCompleted
        ? semantic.success
        : isOverdue
            ? semantic.critical
            : isDueToday
                ? semantic.warning
                : colors.onSurface;

    final (phaseColor, phaseContainer, onPhaseColor, phaseIcon) =
        switch (opportunity.phase) {
      OpportunityPhase.prevention => (
          semantic.info,
          semantic.infoContainer,
          semantic.onInfoContainer,
          Icons.health_and_safety_outlined,
        ),
      OpportunityPhase.readiness => (
          semantic.warning,
          semantic.warningContainer,
          semantic.onWarningContainer,
          Icons.inventory_2_outlined,
        ),
      OpportunityPhase.action => (
          semantic.critical,
          semantic.criticalContainer,
          semantic.onCriticalContainer,
          Icons.emergency_outlined,
        ),
    };

    final (statusColor, statusContainer, onStatusColor) =
        switch (effectiveStatus) {
      OpportunityRequestStatus.open => (
          colors.primary,
          colors.primaryContainer,
          colors.onPrimaryContainer,
        ),
      OpportunityRequestStatus.pending => (
          semantic.warning,
          semantic.warningContainer,
          semantic.onWarningContainer,
        ),
      OpportunityRequestStatus.approved ||
      OpportunityRequestStatus.assigned => (
          semantic.info,
          semantic.infoContainer,
          semantic.onInfoContainer,
        ),
      OpportunityRequestStatus.completed ||
      OpportunityRequestStatus.closed => (
          semantic.success,
          semantic.successContainer,
          semantic.onSuccessContainer,
        ),
    };

    final fillRatio = opportunity.volunteersNeeded <= 0
        ? 0.0
        : (opportunity.volunteersJoined / opportunity.volunteersNeeded)
            .clamp(0.0, 1.0);

    return Card(
      color: cardBackgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: AppRadii.borderLg,
        side: BorderSide(color: cardBorderColor, width: cardBorderWidth),
      ),
      child: AnimatedOpacity(
        opacity: isCompleted ? 0.62 : 1.0,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.borderLg,
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Badges row: phase badge + request status badge + urgency badge + actions
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        children: [
                          if (isOverdue)
                            _StatusPill(
                              icon: Icons.priority_high_rounded,
                              label: 'URGENT',
                              borderColor:
                                  semantic.critical.withValues(alpha: 0.45),
                              backgroundColor: semantic.critical,
                              foregroundColor: semantic.onCritical,
                              iconColor: semantic.onCritical,
                            )
                          else if (isDueToday)
                            _StatusPill(
                              icon: Icons.today_rounded,
                              label: 'DUE TODAY',
                              borderColor:
                                  semantic.warning.withValues(alpha: 0.40),
                              backgroundColor: semantic.warningContainer,
                              foregroundColor: semantic.onWarningContainer,
                              iconColor: semantic.warning,
                            ),
                          _StatusPill(
                            icon: phaseIcon,
                            label: opportunity.phase.label,
                            borderColor: phaseColor.withValues(alpha: 0.30),
                            backgroundColor: phaseContainer,
                            foregroundColor: onPhaseColor,
                            iconColor: phaseColor,
                          ),
                          _StatusPill(
                            label: effectiveStatus.label,
                            borderColor: statusColor.withValues(alpha: 0.30),
                            backgroundColor: statusContainer,
                            foregroundColor: onStatusColor,
                            dotColor: statusColor,
                          ),
                        ],
                      ),
                    ),
                    if (onEdit != null)
                      IconButton(
                        onPressed: onEdit,
                        tooltip: 'Edit opportunity',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.edit_outlined,
                          size: 19,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    if (onDelete != null)
                      IconButton(
                        onPressed: onDelete,
                        tooltip: 'Delete opportunity',
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                          color: colors.error,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm + 2),

                // Title + green check completion toggle row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              opportunity.title,
                              style: textTheme.titleMedium?.copyWith(
                                color: isCompleted
                                    ? colors.onSurfaceVariant
                                    : colors.onSurface,
                                decoration: isCompleted
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              opportunity.location,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Semantics(
                      button: true,
                      label: isCompleted
                          ? 'Mark ${opportunity.title} incomplete'
                          : 'Mark ${opportunity.title} complete',
                      toggled: isCompleted,
                      child: IconButton(
                        onPressed: onToggleCompleted == null
                            ? null
                            : () => onToggleCompleted!(!isCompleted),
                        tooltip:
                            isCompleted ? 'Mark incomplete' : 'Mark complete',
                        icon: Icon(
                          isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.radio_button_unchecked_rounded,
                          size: 26,
                          color: isCompleted
                              ? semantic.success
                              : colors.outline,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                const Divider(height: 1),
                const SizedBox(height: AppSpacing.md),

                // Participant contact + target date metadata
                Row(
                  children: [
                    Expanded(
                      child: _MetaItem(
                        icon: Icons.contact_phone_outlined,
                        label: 'Contact',
                        value: effectiveContact,
                        colors: colors,
                        textTheme: textTheme,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _MetaItem(
                        icon: isOverdue
                            ? Icons.warning_amber_rounded
                            : Icons.event_outlined,
                        label: dueLabel,
                        value: _formatDate(effectiveTargetDate),
                        colors: colors,
                        textTheme: textTheme,
                        iconColor: isOverdue || isDueToday || isCompleted
                            ? dueValueColor
                            : null,
                        valueColor: isOverdue || isDueToday || isCompleted
                            ? dueValueColor
                            : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Volunteer target progress
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.groups_outlined,
                          size: 16,
                          color: colors.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.xs + 2),
                        Text(
                          '${opportunity.volunteersJoined}/${opportunity.volunteersNeeded} volunteers',
                          style: textTheme.labelMedium?.copyWith(
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      opportunity.isFull
                          ? 'Target reached'
                          : '${opportunity.spotsRemaining} spots left',
                      style: textTheme.labelSmall?.copyWith(
                        color: opportunity.isFull
                            ? semantic.success
                            : colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs + 2),
                ClipRRect(
                  borderRadius: AppRadii.borderPill,
                  child: LinearProgressIndicator(
                    value: fillRatio,
                    minHeight: 6,
                    color: isCompleted ? semantic.success : phaseColor,
                    backgroundColor: colors.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.borderColor,
    required this.backgroundColor,
    required this.foregroundColor,
    this.icon,
    this.iconColor,
    this.dotColor,
  });

  final String label;
  final Color borderColor;
  final Color backgroundColor;
  final Color foregroundColor;
  final IconData? icon;
  final Color? iconColor;
  final Color? dotColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppRadii.borderPill,
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: iconColor ?? foregroundColor),
            const SizedBox(width: AppSpacing.xs),
          ] else if (dotColor != null) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: AppSpacing.xs + 2),
          ],
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: foregroundColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetaItem extends StatelessWidget {
  const _MetaItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.colors,
    required this.textTheme,
    this.iconColor,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final ColorScheme colors;
  final TextTheme textTheme;
  final Color? iconColor;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            icon,
            size: 16,
            color: iconColor ?? colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: AppSpacing.xs + 2),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall?.copyWith(
                  color: valueColor ?? colors.onSurfaceVariant,
                  fontWeight: valueColor != null ? FontWeight.w700 : null,
                ),
              ),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodySmall?.copyWith(
                  color: valueColor ?? colors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
