import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/opportunity_model.dart';
import '../models/user_model.dart';
import '../providers/auth_provider.dart';
import '../providers/opportunities_provider.dart';
import '../theme/app-theme.dart';
import '../widgets/opportunity_card.dart';
import 'post_opportunity_screen.dart';

/// Filter options displayed as interactive chips on [BoardScreen].
enum OpportunityBoardFilter { all, urgent, today, upcoming, done }

/// Authenticated Volentra community response board with personalised
/// time-of-day greeting, current date, live user/session data, resolved
/// progress summary, interactive filter chips with live counts, date-sorted
/// sections, floating action button to post new opportunities, and a confirmed
/// logout flow.
class BoardScreen extends StatefulWidget {
  const BoardScreen({
    super.key,
    this.onLogout,
    this.now,
  });

  /// Invoked after the user confirms logout in the confirmation dialog.
  final VoidCallback? onLogout;

  /// Optional clock override for deterministic display/testing.
  final DateTime? now;

  @override
  State<BoardScreen> createState() => _BoardScreenState();
}

class _BoardScreenState extends State<BoardScreen> {
  OpportunityBoardFilter _selectedFilter = OpportunityBoardFilter.all;

  void _selectFilter(OpportunityBoardFilter filter) {
    setState(() {
      if (filter != OpportunityBoardFilter.all && _selectedFilter == filter) {
        _selectedFilter = OpportunityBoardFilter.all;
      } else {
        _selectedFilter = filter;
      }
    });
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

  Future<void> _openPostOpportunity(BuildContext context) async {
    final posted = await Navigator.of(context).push<PostedOpportunity>(
      MaterialPageRoute<PostedOpportunity>(
        builder: (_) => const PostOpportunityScreen(),
      ),
    );
    if (posted == null || !context.mounted) return;

    final provider = context.read<OpportunitiesProvider>();
    final created = provider.addOpportunity(
      title: posted.opportunity.title,
      phase: posted.opportunity.phase,
      location: posted.opportunity.location,
      participantContact: posted.participantContact,
      notes: posted.opportunity.summary,
      requestStatus: posted.requestStatus,
      volunteersNeeded: posted.opportunity.volunteersNeeded,
      neededByDate: posted.opportunity.scheduledDate,
      urgency: posted.opportunity.urgency,
      requiredSkills: posted.opportunity.requiredSkills,
    );

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (created == null) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Unable to add opportunity.',
            ),
          ),
        );
      return;
    }

    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Posted "${created.title}" to the board.')),
      );
  }

  Future<void> _openEditOpportunity(
    BuildContext context,
    Opportunity opportunity,
  ) async {
    final provider = context.read<OpportunitiesProvider>();
    final posted = await Navigator.of(context).push<PostedOpportunity>(
      MaterialPageRoute<PostedOpportunity>(
        builder: (_) => PostOpportunityScreen(
          initialOpportunity: opportunity,
          initialParticipantContact: provider.contactFor(opportunity),
          initialRequestStatus: provider.statusFor(opportunity),
          onDelete: () {
            provider.deleteOpportunity(opportunity.id);
            ScaffoldMessenger.maybeOf(context)
              ?..hideCurrentSnackBar()
              ..showSnackBar(
                SnackBar(
                  content: Text('Deleted "${opportunity.title}".'),
                ),
              );
          },
        ),
      ),
    );
    if (posted == null || !context.mounted) return;

    final updated = provider.updateOpportunity(
      id: opportunity.id,
      title: posted.opportunity.title,
      phase: posted.opportunity.phase,
      location: posted.opportunity.location,
      participantContact: posted.participantContact,
      notes: posted.opportunity.summary,
      requestStatus: posted.requestStatus,
      volunteersNeeded: posted.opportunity.volunteersNeeded,
      neededByDate: posted.opportunity.scheduledDate,
      urgency: posted.opportunity.urgency,
      requiredSkills: posted.opportunity.requiredSkills,
    );

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (updated == null) {
      messenger
        ?..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              provider.errorMessage ?? 'Unable to update opportunity.',
            ),
          ),
        );
      return;
    }

    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Updated "${updated.title}".')),
      );
  }

  Future<void> _confirmDeleteOpportunity(
    BuildContext context,
    Opportunity opportunity,
  ) async {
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
          'Remove "${opportunity.title}" from your board? This action cannot '
          'be undone.',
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
    if (confirmed != true || !context.mounted) return;
    final removed =
        context.read<OpportunitiesProvider>().deleteOpportunity(opportunity.id);
    if (!removed) return;
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Deleted "${opportunity.title}".')),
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
    final opportunitiesProvider = context.watch<OpportunitiesProvider>();
    final opportunities = opportunitiesProvider.opportunities;
    final user = auth.currentUser;

    final currentDate = widget.now ?? DateTime.now();
    final formattedDate = _formatDate(currentDate);
    final displayName = user?.name ?? 'Responder';
    final firstName = displayName.trim().split(RegExp(r'\s+')).first;
    final greeting = '${_greetingFor(currentDate)}, $firstName';

    final actionCount = opportunitiesProvider.actionCount;
    final completedCount = opportunitiesProvider.completedCount;
    final sections = opportunitiesProvider.sectionsFor(reference: currentDate);
    final showUrgent = _selectedFilter == OpportunityBoardFilter.all ||
        _selectedFilter == OpportunityBoardFilter.urgent;
    final showToday = _selectedFilter == OpportunityBoardFilter.all ||
        _selectedFilter == OpportunityBoardFilter.today;
    final showUpcoming = _selectedFilter == OpportunityBoardFilter.all ||
        _selectedFilter == OpportunityBoardFilter.upcoming;
    final showDone = _selectedFilter == OpportunityBoardFilter.all ||
        _selectedFilter == OpportunityBoardFilter.done;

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
        onPressed: () => _openPostOpportunity(context),
        tooltip: 'Post opportunity',
        icon: const Icon(Icons.add_rounded),
        label: const Text('Post opportunity'),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth >= 1080
                ? 1040.0
                : constraints.maxWidth >= 900
                    ? 960.0
                    : 680.0;
            final isWide = constraints.maxWidth >= 700;
            final useTwoColumns = constraints.maxWidth >= 860;

            return RefreshIndicator(
              onRefresh: () async {
                await opportunitiesProvider.refresh();
                if (!context.mounted) return;
                ScaffoldMessenger.maybeOf(context)
                  ?..hideCurrentSnackBar()
                  ..showSnackBar(
                    const SnackBar(
                      content: Text('Board refreshed.'),
                      duration: Duration(seconds: 2),
                    ),
                  );
              },
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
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
                                value: '${opportunities.length}',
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
                                    value: '${opportunities.length}',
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
                            '${opportunities.length} listed',
                            style: textTheme.labelMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Resolved progress summary card
                      _ResolvedProgressCard(
                        completedCount: sections.completed.length,
                        totalCount: opportunities.length,
                        urgentCount: sections.urgent.length,
                        todayCount: sections.neededToday.length,
                        semantic: semantic,
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Interactive filter chips with live counts
                      _BoardFilterChips(
                        selectedFilter: _selectedFilter,
                        totalCount: opportunities.length,
                        urgentCount: sections.urgent.length,
                        todayCount: sections.neededToday.length,
                        upcomingCount: sections.upcoming.length,
                        doneCount: sections.completed.length,
                        onSelected: _selectFilter,
                        semantic: semantic,
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 240),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: opportunities.isEmpty
                            ? _EmptyBoardState(
                                key: const ValueKey('empty-board'),
                                onPostOpportunity: () =>
                                    _openPostOpportunity(context),
                              )
                            : Column(
                                key: ValueKey<OpportunityBoardFilter>(
                                  _selectedFilter,
                                ),
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (showUrgent) ...[
                                    _OpportunitySection(
                                      title: 'Urgent',
                                      subtitle:
                                          'Overdue · Oldest due date first',
                                      emptyMessage:
                                          'No overdue requests right now.',
                                      icon: Icons.priority_high_rounded,
                                      accent: semantic.critical,
                                      badgeBackground:
                                          semantic.criticalContainer,
                                      badgeForeground:
                                          semantic.onCriticalContainer,
                                      items: sections.urgent,
                                      provider: opportunitiesProvider,
                                      currentDate: currentDate,
                                      useTwoColumns: useTwoColumns,
                                      isFiltered: _selectedFilter !=
                                          OpportunityBoardFilter.all,
                                      onPostOpportunity: () =>
                                          _openPostOpportunity(context),
                                      onResetFilter: () => _selectFilter(
                                        OpportunityBoardFilter.all,
                                      ),
                                      onEdit: (opp) =>
                                          _openEditOpportunity(context, opp),
                                      onDelete: (opp) =>
                                          _confirmDeleteOpportunity(
                                        context,
                                        opp,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xl),
                                  ],
                                  if (showToday) ...[
                                    _OpportunitySection(
                                      title: 'Needed Today',
                                      subtitle: 'Due today · Earliest first',
                                      emptyMessage: 'Nothing due today.',
                                      icon: Icons.today_rounded,
                                      accent: semantic.warning,
                                      badgeBackground:
                                          semantic.warningContainer,
                                      badgeForeground:
                                          semantic.onWarningContainer,
                                      items: sections.neededToday,
                                      provider: opportunitiesProvider,
                                      currentDate: currentDate,
                                      useTwoColumns: useTwoColumns,
                                      isFiltered: _selectedFilter !=
                                          OpportunityBoardFilter.all,
                                      onPostOpportunity: () =>
                                          _openPostOpportunity(context),
                                      onResetFilter: () => _selectFilter(
                                        OpportunityBoardFilter.all,
                                      ),
                                      onEdit: (opp) =>
                                          _openEditOpportunity(context, opp),
                                      onDelete: (opp) =>
                                          _confirmDeleteOpportunity(
                                        context,
                                        opp,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xl),
                                  ],
                                  if (showUpcoming) ...[
                                    _OpportunitySection(
                                      title: 'Upcoming',
                                      subtitle:
                                          'Scheduled ahead · Soonest first',
                                      emptyMessage:
                                          'No upcoming requests scheduled.',
                                      icon: Icons.upcoming_outlined,
                                      accent: colors.primary,
                                      badgeBackground: colors.primaryContainer,
                                      badgeForeground:
                                          colors.onPrimaryContainer,
                                      items: sections.upcoming,
                                      provider: opportunitiesProvider,
                                      currentDate: currentDate,
                                      useTwoColumns: useTwoColumns,
                                      isFiltered: _selectedFilter !=
                                          OpportunityBoardFilter.all,
                                      onPostOpportunity: () =>
                                          _openPostOpportunity(context),
                                      onResetFilter: () => _selectFilter(
                                        OpportunityBoardFilter.all,
                                      ),
                                      onEdit: (opp) =>
                                          _openEditOpportunity(context, opp),
                                      onDelete: (opp) =>
                                          _confirmDeleteOpportunity(
                                        context,
                                        opp,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.xl),
                                  ],
                                  if (showDone) ...[
                                    _OpportunitySection(
                                      title: 'Completed',
                                      subtitle: 'Closed · Most recent first',
                                      emptyMessage:
                                          'No completed requests yet.',
                                      icon: Icons.check_circle_outline_rounded,
                                      accent: semantic.success,
                                      badgeBackground:
                                          semantic.successContainer,
                                      badgeForeground:
                                          semantic.onSuccessContainer,
                                      items: sections.completed,
                                      provider: opportunitiesProvider,
                                      currentDate: currentDate,
                                      useTwoColumns: useTwoColumns,
                                      isFiltered: _selectedFilter !=
                                          OpportunityBoardFilter.all,
                                      onPostOpportunity: () =>
                                          _openPostOpportunity(context),
                                      onResetFilter: () => _selectFilter(
                                        OpportunityBoardFilter.all,
                                      ),
                                      onEdit: (opp) =>
                                          _openEditOpportunity(context, opp),
                                      onDelete: (opp) =>
                                          _confirmDeleteOpportunity(
                                        context,
                                        opp,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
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
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ResolvedProgressCard extends StatelessWidget {
  const _ResolvedProgressCard({
    required this.completedCount,
    required this.totalCount,
    required this.urgentCount,
    required this.todayCount,
    required this.semantic,
  });

  final int completedCount;
  final int totalCount;
  final int urgentCount;
  final int todayCount;
  final VolentraSemanticColors semantic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final progress = totalCount == 0
        ? 0.0
        : (completedCount / totalCount).clamp(0.0, 1.0);

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: progress),
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
          builder: (context, animatedProgress, _) {
            final percent = (animatedProgress * 100).round();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.task_alt_rounded,
                      size: 20,
                      color: semantic.success,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        'Resolved progress',
                        style: textTheme.titleSmall?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '$percent%',
                      style: textTheme.titleSmall?.copyWith(
                        color: semantic.success,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: AppRadii.borderPill,
                  child: LinearProgressIndicator(
                    value: animatedProgress,
                    minHeight: 8,
                    color: semantic.success,
                    backgroundColor: colors.surfaceContainerHighest,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '$completedCount of $totalCount resolved · '
                  '$urgentCount urgent · $todayCount due today',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BoardFilterChips extends StatelessWidget {
  const _BoardFilterChips({
    required this.selectedFilter,
    required this.totalCount,
    required this.urgentCount,
    required this.todayCount,
    required this.upcomingCount,
    required this.doneCount,
    required this.onSelected,
    required this.semantic,
  });

  final OpportunityBoardFilter selectedFilter;
  final int totalCount;
  final int urgentCount;
  final int todayCount;
  final int upcomingCount;
  final int doneCount;
  final ValueChanged<OpportunityBoardFilter> onSelected;
  final VolentraSemanticColors semantic;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: Text('All ($totalCount)'),
            selected: selectedFilter == OpportunityBoardFilter.all,
            onSelected: (_) => onSelected(OpportunityBoardFilter.all),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilterChip(
            avatar: Icon(
              Icons.priority_high_rounded,
              size: 16,
              color: semantic.critical,
            ),
            label: Text('Urgent ($urgentCount)'),
            selected: selectedFilter == OpportunityBoardFilter.urgent,
            selectedColor: semantic.criticalContainer,
            checkmarkColor: semantic.onCriticalContainer,
            onSelected: (_) => onSelected(OpportunityBoardFilter.urgent),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilterChip(
            avatar: Icon(
              Icons.today_rounded,
              size: 16,
              color: semantic.warning,
            ),
            label: Text('Today ($todayCount)'),
            selected: selectedFilter == OpportunityBoardFilter.today,
            selectedColor: semantic.warningContainer,
            checkmarkColor: semantic.onWarningContainer,
            onSelected: (_) => onSelected(OpportunityBoardFilter.today),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilterChip(
            avatar: Icon(
              Icons.upcoming_outlined,
              size: 16,
              color: colors.primary,
            ),
            label: Text('Upcoming ($upcomingCount)'),
            selected: selectedFilter == OpportunityBoardFilter.upcoming,
            selectedColor: colors.primaryContainer,
            checkmarkColor: colors.onPrimaryContainer,
            onSelected: (_) => onSelected(OpportunityBoardFilter.upcoming),
          ),
          const SizedBox(width: AppSpacing.sm),
          FilterChip(
            avatar: Icon(
              Icons.check_circle_outline_rounded,
              size: 16,
              color: semantic.success,
            ),
            label: Text('Done ($doneCount)'),
            selected: selectedFilter == OpportunityBoardFilter.done,
            selectedColor: semantic.successContainer,
            checkmarkColor: semantic.onSuccessContainer,
            onSelected: (_) => onSelected(OpportunityBoardFilter.done),
          ),
        ],
      ),
    );
  }
}

class _EmptyBoardState extends StatelessWidget {
  const _EmptyBoardState({
    super.key,
    required this.onPostOpportunity,
  });

  final VoidCallback onPostOpportunity;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xl,
          vertical: AppSpacing.xxxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: AppRadii.borderXl,
              ),
              child: Icon(
                Icons.volunteer_activism_outlined,
                size: 32,
                color: colors.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              'No volunteer opportunities yet',
              textAlign: TextAlign.center,
              style: textTheme.titleLarge?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Publish your first prevention, readiness, or action request to '
              'coordinate your local Volentra response team.',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            FilledButton.icon(
              onPressed: onPostOpportunity,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Post first opportunity'),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpportunitySection extends StatelessWidget {
  const _OpportunitySection({
    required this.title,
    required this.subtitle,
    required this.emptyMessage,
    required this.icon,
    required this.accent,
    required this.badgeBackground,
    required this.badgeForeground,
    required this.items,
    required this.provider,
    required this.currentDate,
    required this.useTwoColumns,
    required this.isFiltered,
    required this.onPostOpportunity,
    required this.onResetFilter,
    required this.onEdit,
    required this.onDelete,
  });

  final String title;
  final String subtitle;
  final String emptyMessage;
  final IconData icon;
  final Color accent;
  final Color badgeBackground;
  final Color badgeForeground;
  final List<Opportunity> items;
  final OpportunitiesProvider provider;
  final DateTime currentDate;
  final bool useTwoColumns;
  final bool isFiltered;
  final VoidCallback onPostOpportunity;
  final VoidCallback onResetFilter;
  final ValueChanged<Opportunity> onEdit;
  final ValueChanged<Opportunity> onDelete;

  Widget _buildCard(Opportunity opportunity) {
    return OpportunityCard(
      opportunity: opportunity,
      isCompleted: provider.isCompleted(opportunity.id),
      requestStatus: provider.statusFor(opportunity),
      participantContact: provider.contactFor(opportunity),
      targetDate: opportunity.scheduledDate,
      now: currentDate,
      onTap: () => onEdit(opportunity),
      onEdit: () => onEdit(opportunity),
      onDelete: () => onDelete(opportunity),
      onToggleCompleted: (checked) {
        provider.toggleComplete(opportunity.id, checked);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: badgeBackground,
                borderRadius: AppRadii.borderSm,
              ),
              child: Icon(icon, size: 18, color: accent),
            ),
            const SizedBox(width: AppSpacing.sm + 2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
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
                color: badgeBackground,
                borderRadius: AppRadii.borderPill,
                border: Border.all(color: accent.withValues(alpha: 0.30)),
              ),
              child: Text(
                '${items.length}',
                style: textTheme.labelMedium?.copyWith(
                  color: badgeForeground,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        if (items.isEmpty)
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: AppRadii.borderMd,
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 18, color: accent),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        emptyMessage,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
                if (isFiltered) ...[
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      FilledButton.tonalIcon(
                        onPressed: onPostOpportunity,
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add opportunity'),
                      ),
                      TextButton(
                        onPressed: onResetFilter,
                        child: const Text('Show all'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          )
        else if (useTwoColumns)
          Column(
            children: [
              for (var i = 0; i < items.length; i += 2) ...[
                if (i > 0) const SizedBox(height: AppSpacing.md),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildCard(items[i])),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: i + 1 < items.length
                          ? _buildCard(items[i + 1])
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ],
            ],
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.md),
            itemBuilder: (context, index) => _buildCard(items[index]),
          ),
      ],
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
