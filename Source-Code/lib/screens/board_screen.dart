import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import '../theme/app-theme.dart';

/// Authenticated Volentra community response board shown after login or
/// automatic persistent session restoration.
class BoardScreen extends StatelessWidget {
  const BoardScreen({
    super.key,
    this.onLogout,
  });

  /// Optional override invoked when the user taps **Log out**.
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final semantic = VolentraSemanticColors.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final user = context.watch<AuthProvider>().currentUser;

    final displayName = user?.name ?? 'Responder';
    final displayEmail = user?.email ?? '';
    final roleLabel = (user?.role ?? 'volunteer').toUpperCase();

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
            onPressed: onLogout ?? () => context.read<AuthProvider>().logout(),
            tooltip: 'Log out',
            icon: const Icon(Icons.logout_rounded),
          ),
          const SizedBox(width: AppSpacing.xs),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final maxWidth = constraints.maxWidth >= 900 ? 960.0 : 680.0;
            final isWide = constraints.maxWidth >= 700;

            return SingleChildScrollView(
              padding: AppSpacing.screenPadding,
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Signed-in responder greeting banner
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.xl),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: isDark
                                ? [
                                    const Color(0xFF133A52),
                                    const Color(0xFF0A4F4A),
                                  ]
                                : [colors.primary, colors.secondary],
                          ),
                          borderRadius: AppRadii.borderXl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              'Welcome back, $displayName',
                              style: textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                              ),
                            ),
                            if (displayEmail.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                displayEmail,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.85),
                                ),
                              ),
                            ],
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              'Your local civic response board is synced and '
                              'ready for active dispatch coordination.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xl),

                      // Summary metrics
                      if (isWide)
                        Row(
                          children: [
                            Expanded(
                              child: _BoardMetricCard(
                                label: 'Active Alerts',
                                value: '3',
                                icon: Icons.warning_amber_rounded,
                                accent: semantic.warning,
                                containerColor: semantic.warningContainer,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: _BoardMetricCard(
                                label: 'Teams On Duty',
                                value: '12',
                                icon: Icons.groups_rounded,
                                accent: colors.primary,
                                containerColor: colors.primaryContainer,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: _BoardMetricCard(
                                label: 'Resolved Today',
                                value: '8',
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
                                    label: 'Active Alerts',
                                    value: '3',
                                    icon: Icons.warning_amber_rounded,
                                    accent: semantic.warning,
                                    containerColor: semantic.warningContainer,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: _BoardMetricCard(
                                    label: 'Teams On Duty',
                                    value: '12',
                                    icon: Icons.groups_rounded,
                                    accent: colors.primary,
                                    containerColor: colors.primaryContainer,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            _BoardMetricCard(
                              label: 'Resolved Today',
                              value: '8',
                              icon: Icons.check_circle_outline_rounded,
                              accent: semantic.success,
                              containerColor: semantic.successContainer,
                            ),
                          ],
                        ),
                      const SizedBox(height: AppSpacing.xxl),

                      Text(
                        'Community Dispatch Board',
                        style: textTheme.titleLarge?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _BoardFeedItem(
                        title: 'Waterlogging cleared near Central Market',
                        subtitle: 'Ward 4 · Verified by Field Team B · 12m ago',
                        badge: 'Resolved',
                        badgeColor: semantic.success,
                        badgeContainer: semantic.successContainer,
                        onBadgeColor: semantic.onSuccessContainer,
                        icon: Icons.water_drop_outlined,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _BoardFeedItem(
                        title: 'Medical supply check requested at East Shelter',
                        subtitle: 'Zone 2 · Needs 2 volunteers · 28m ago',
                        badge: 'Priority',
                        badgeColor: semantic.warning,
                        badgeContainer: semantic.warningContainer,
                        onBadgeColor: semantic.onWarningContainer,
                        icon: Icons.medical_services_outlined,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      _BoardFeedItem(
                        title: 'Evening traffic escort schedule published',
                        subtitle: 'Civic Hub · Updated for tonight · 1h ago',
                        badge: 'Advisory',
                        badgeColor: semantic.info,
                        badgeContainer: semantic.infoContainer,
                        onBadgeColor: semantic.onInfoContainer,
                        icon: Icons.campaign_outlined,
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

class _BoardFeedItem extends StatelessWidget {
  const _BoardFeedItem({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.badgeColor,
    required this.badgeContainer,
    required this.onBadgeColor,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final String badge;
  final Color badgeColor;
  final Color badgeContainer;
  final Color onBadgeColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colors.surfaceContainer,
                borderRadius: AppRadii.borderMd,
              ),
              child: Icon(icon, color: colors.primary, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm + 2,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: badgeContainer,
                borderRadius: AppRadii.borderPill,
                border: Border.all(
                  color: badgeColor.withValues(alpha: 0.28),
                ),
              ),
              child: Text(
                badge,
                style: textTheme.labelSmall?.copyWith(
                  color: onBadgeColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
