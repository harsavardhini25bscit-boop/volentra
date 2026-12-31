import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../app-routes.dart';
import '../providers/auth_provider.dart';
import '../theme/app-theme.dart';
import 'board_screen.dart';
import 'welcome_screen.dart';

/// Restores persistent authentication state on startup, shows a branded loading
/// indicator while checking local storage, and automatically routes signed-in
/// users directly to [BoardScreen].
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    final Widget child;
    if (!auth.isInitialized) {
      child = const _StartupLoadingView(key: ValueKey('auth-loading'));
    } else if (auth.isAuthenticated) {
      child = BoardScreen(
        key: const ValueKey('auth-board'),
        onLogout: () async {
          await context.read<AuthProvider>().logout();
          if (context.mounted) {
            AppRoutes.resetToWelcome(context);
          }
        },
      );
    } else {
      child = WelcomeScreen(
        key: const ValueKey('auth-welcome'),
        onLogin: () => AppRoutes.openLogin(context),
        onRegister: () => AppRoutes.openRegister(context),
      );
    }

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      child: child,
    );
  }
}

class _StartupLoadingView extends StatelessWidget {
  const _StartupLoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              isDark
                  ? colors.surfaceContainerLow
                  : colors.primaryContainer.withValues(alpha: 0.4),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: Center(
          child: Padding(
            padding: AppSpacing.screenPadding,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [colors.primary, colors.secondary],
                    ),
                    borderRadius: AppRadii.borderXl,
                    boxShadow: [
                      BoxShadow(
                        color: colors.primary.withValues(alpha: 0.24),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.shield_rounded,
                    color: Colors.white,
                    size: 36,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  'Volentra',
                  style: textTheme.headlineMedium?.copyWith(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'Checking your session…',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),
                Semantics(
                  label: 'Loading authentication state',
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.8,
                      color: colors.primary,
                    ),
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
