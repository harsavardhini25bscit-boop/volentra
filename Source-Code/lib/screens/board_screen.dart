import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/opportunity_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../theme/app-theme.dart';
import '../widgets/opportunity_card.dart';
import 'post_opportunity_screen.dart';

/// Authenticated Volentra community response board with personalised
/// time-of-day greeting, current date, live user/session data, opportunities
/// list rendered via [ListView.separated], floating action button to post new
/// opportunities, and a confirmed logout flow.
class BoardScreen extends StatefulWidget {
  const BoardScreen({
    super.key,
    this.onLogout,
    this.now,
    this.initialOpportunities,
  });

  /// Invoked after the user confirms logout in the confirmation dialog.
  final VoidCallback? onLogout;

  /// Optional clock override for deterministic display/testing.
  final DateTime? now;

  /// Optional initial opportunity list override; defaults to
  /// [SampleOpportunities.all].
  final List<Opportunity>? initialOpportunities;

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  late final List<Opportunity> _opportunities;
  final Set<String> _completedIds = <String>{};
  final Map<String, String> _contactOverrides = <String, String>{};
  final Map<String, OpportunityRequestStatus> _statusOverrides =
      <String, OpportunityRequestStatus>{};

  @override
  void initState() {
    super.initState();
    _opportunities = List<Opportunity>.of(
      widget.initialOpportunities ?? SampleOpportunities.all,
    );
  }

  String _greetingFor(DateTime dateTime) {
    final hour = dateTime.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  String _formatDate(DateTime dateTime) {
    const weekdays = <String>[
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    const months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    final weekday = weekdays[dateTime.weekday - 1];
    final month = months[dateTime.month - 1];
    return '$weekday, ${dateTime.day} $month ${dateTime.year}';
  }

  String _formatShortDate(DateTime dateTime) {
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

  OpportunityRequestStatus _statusFor(Opportunity opportunity) {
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

  Future<void> _openPostOpportunity() async {
    final posted = await Navigator.of(context).push<PostedOpportunity>(
      MaterialPageRoute<PostedOpportunity>(
        builder: (_) => const PostOpportunityScreen(),
      ),
    );
    if (posted == null || !mounted) return;
    final created = posted.opportunity;
    setState(() {
      _opportunities.insert(0, created);
      _contactOverrides[created.id] = posted.participantContact;
      _statusOverrides[created.id] = posted.requestStatus;
      if (posted.requestStatus == OpportunityRequestStatus.completed) {
        _completedIds.add(created.id);
      }
    });
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Posted "${created.title}" to the board.')),
      );
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final colors = Theme.of(context).colorScheme;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: Icon(
          Icons.logout_rounded,
          color: colors.error,
          size: 28,
        ),
        title: const Text('Log out of Volentra?'),
        content: const Text(
          'You will be signed out of this session. Your registered account '
          'remains saved locally so you can log back in anytime.',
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
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    if (widget.onLogout != null) {
      widget.onLogout!();
      return;
    }
    await context.read<AuthProvider>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final semantic = VolentraSemanticColors.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final auth = context.watch<AuthProvider>();
    final user = auth.currentUser;

    final currentDate = widget.now ?? DateTime.now();
    final formattedDate = _formatDate(currentDate);
    final displayName = user?.name ?? 'Responder';
    final firstName = displayName.trim().split(RegExp(r'\s+')).first;
    final greeting = '${_greetingFor(currentDate)}, $firstName';

    final actionCount = _opportunities
        .where((opp) => opp.phase == OpportunityPhase.action)
        .length;
    final completedCount = _completedIds.length;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [colors.primary, colors.secondary],
                ),
                borderRadius: AppRadii.borderSm,
              ),
              child: const Icon(
                Icons.shield_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            const Text('Volentra Board'),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () => _confirmLogout(context),
            tooltip: 'Log out',
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openPostOpportunity,
        tooltip: 'Post opportunity',
        icon: const Icon(Icons.add_rounded),
        label: const Text('Post opportunity'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth >= 900 ? 960.0 : 680.0;
            final isWide = constraints.maxWidth >= 700;

            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.lg,
                AppSpacing.section * 2,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Personalised greeting + current date banner
                      _GreetingBanner(
                        greeting: greeting,
                        displayName: displayName,
                        email: user?.email ?? '',
                        roleLabel: (user?.role ?? 'volunteer').toUpperCase(),
                        formattedDate: formattedDate,
                        colors: colors,
                        textTheme: textTheme,
                        semantic: semantic,
                        isDark: isDark,
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Summary metrics
                      if (isWide)
                        Row(
                          children: [
                            Expanded(
                              child: _BoardMetricCard(
                                label: 'Opportunities',
                                value: '${_opportunities.length}',
                                icon: Icons.volunteer_activism_outlined,
                                accent: colors.primary,
                                containerColor: colors.primaryContainer,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: _BoardMetricCard(
                                label: 'Action Phase',
                                value: '$actionCount',
                                icon: Icons.warning_amber_rounded,
                                accent: semantic.warning,
                                containerColor: semantic.warningContainer,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: _BoardMetricCard(
                                label: 'Completed',
                                value: '$completedCount',
                                icon: Icons.check_circle_outline_rounded,
                                accent: semantic.success,
                                containerColor: semantic.successContainer,
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _BoardMetricCard(
                                    label: 'Opportunities',
                                    value: '${_opportunities.length}',
                                    icon: Icons.volunteer_activism_outlined,
                                    accent: colors.primary,
                                    containerColor: colors.primaryContainer,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: _BoardMetricCard(
                                    label: 'Action Phase',
                                    value: '$actionCount',
                                    icon: Icons.warning_amber_rounded,
                                    accent: semantic.warning,
                                    containerColor: semantic.warningContainer,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _BoardMetricCard(
                              label: 'Completed',
                              value: '$completedCount',
                              icon: Icons.check_circle_outline_rounded,
                              accent: semantic.success,
                              containerColor: semantic.successContainer,
                            ),
                          ],
                        ),
                      const SizedBox(height: AppSpacing.xxl),

                      // Current account & session data card
                      Text(
                        'Current Account Data',
                        style: textTheme.titleLarge?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _CurrentDataCard(
                        user: user,
                        currentDate: formattedDate,
                        memberSince: user != null
                            ? _formatShortDate(user.createdAt)
                            : '—',
                        registeredCount: auth.registeredUsers.length,
                        colors: colors,
                        textTheme: textTheme,
                        semantic: semantic,
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Volunteer Opportunities',
                            style: textTheme.titleLarge?.copyWith(
                              color: colors.onSurface,
                            ),
                          ),
                          Text(
                            '${_opportunities.length} listed',
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _opportunities.length,
                        separatorBuilder: (_, _) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (context, index) {
                          final opportunity = _opportunities[index];
                          final isCompleted =
                              _completedIds.contains(opportunity.id);
                          return OpportunityCard(
                            opportunity: opportunity,
                            isCompleted: isCompleted,
                            requestStatus: _statusFor(opportunity),
                            participantContact:
                                _contactOverrides[opportunity.id] ??
                                    opportunity.organization,
                            targetDate: opportunity.scheduledDate,
                            onToggleCompleted: (checked) {
                              setState(() {
                                if (checked) {
                                  _completedIds.add(opportunity.id);
                                } else {
                                  _completedIds.remove(opportunity.id);
                                }
                              });
                            },
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.xxl),

                      // Explicit bottom logout action
                      OutlinedButton.icon(
                        onPressed: () => _confirmLogout(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: colors.error,
                          side: BorderSide(
                            color: colors.error.withValues(alpha: 0.6),
                          ),
                        ),
                        icon: const Icon(Icons.logout_rounded),
                        label: const Text('Log out'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GreetingBanner extends StatelessWidget {
  const _GreetingBanner({
    required this.greeting,
    required this.displayName,
    required this.email,
    required this.roleLabel,
    required this.formattedDate,
    required this.colors,
    required this.textTheme,
    required this.semantic,
    required this.isDark,
  });

  final String greeting;
  final String displayName;
  final String email;
  final String roleLabel;
  final String formattedDate;
  final ColorScheme colors;
  final TextTheme textTheme;
  final VolentraSemanticColors semantic;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF133A52), const Color(0xFF0A4F4A)]
              : [colors.primary, colors.secondary],
        ),
        borderRadius: AppRadii.borderXl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: AppRadii.borderPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.verified_user_rounded,
                      size: 14,
                      color: semantic.successContainer,
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Text(
                      roleLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: AppRadii.borderPill,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      size: 13,
                      color: Colors.white,
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Text(
                      formattedDate,
                      style: textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            greeting,
            style: textTheme.headlineMedium?.copyWith(
              color: Colors.white,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            email.isNotEmpty ? '$displayName · $email' : displayName,
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Your local civic response board is synced and ready for active '
            'dispatch coordination.',
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _CurrentDataCard extends StatelessWidget {
  const _CurrentDataCard({
    required this.user,
    required this.currentDate,
    required this.memberSince,
    required this.registeredCount,
    required this.colors,
    required this.textTheme,
    required this.semantic,
  });

  final UserModel? user;
  final String currentDate;
  final String memberSince;
  final int registeredCount;
  final ColorScheme colors;
  final TextTheme textTheme;
  final VolentraSemanticColors semantic;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          children: [
            _DataRow(
              icon: Icons.person_outline_rounded,
              label: 'Full name',
              value: user?.name ?? 'Guest Responder',
              colors: colors,
              textTheme: textTheme,
            ),
            const Divider(height: AppSpacing.xl),
            _DataRow(
              icon: Icons.mail_outline_rounded,
              label: 'Email',
              value: user?.email ?? '—',
              colors: colors,
              textTheme: textTheme,
            ),
            const Divider(height: AppSpacing.xl),
            _DataRow(
              icon: Icons.calendar_month_outlined,
              label: 'Current date',
              value: currentDate,
              colors: colors,
              textTheme: textTheme,
            ),
            const Divider(height: AppSpacing.xl),
            _DataRow(
              icon: Icons.badge_outlined,
              label: 'Role',
              value: user?.role ?? 'volunteer',
              colors: colors,
              textTheme: textTheme,
            ),
            const Divider(height: AppSpacing.xl),
            _DataRow(
              icon: Icons.history_rounded,
              label: 'Member since',
              value: memberSince,
              colors: colors,
              textTheme: textTheme,
            ),
            const Divider(height: AppSpacing.xl),
            _DataRow(
              icon: Icons.storage_rounded,
              label: 'Local accounts stored',
              value: '$registeredCount',
              colors: colors,
              textTheme: textTheme,
              valueColor: semantic.success,
            ),
          ],
        ),
      ),
    );
  }
}

class _DataRow extends StatelessWidget {
  const _DataRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.colors,
    required this.textTheme,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final ColorScheme colors;
  final TextTheme textTheme;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: colors.onSurfaceVariant),
        const SizedBox(width: AppSpacing.sm + 2),
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: textTheme.bodyMedium?.copyWith(
              color: valueColor ?? colors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _BoardMetricCard extends StatelessWidget {
  const _BoardMetricCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.containerColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final Color containerColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: containerColor,
                borderRadius: AppRadii.borderMd,
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: textTheme.headlineSmall?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    label,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
