import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'screens/auth_gate.dart';
import 'screens/board_screen.dart';
import 'screens/login_screen.dart';
import 'screens/post_opportunity_screen.dart';
import 'screens/register_screen.dart';
import 'screens/welcome_screen.dart';

/// Centralized named route definitions and navigation helpers for Volentra's
/// startup gate, authentication flow, community board, and opportunity posting.
abstract final class AppRoutes {
  static const String welcome = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String board = '/board';
  static const String postOpportunity = '/opportunities/new';

  /// Default entry route for the Volentra app.
  static const String initialRoute = welcome;

  /// Named route table suitable for `MaterialApp.routes`.
  static Map<String, WidgetBuilder> get routes => <String, WidgetBuilder>{
        welcome: _buildWelcome,
        login: _buildLogin,
        register: _buildRegister,
        board: _buildBoard,
        postOpportunity: _buildPostOpportunity,
      };

  /// Route generator using [AuthGate] for `/` so persistent startup state is
  /// always checked cleanly, with a safe fallback to [WelcomeScreen].
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final WidgetBuilder builder = switch (settings.name) {
      welcome => (_) => const AuthGate(),
      login => _buildLogin,
      register => _buildRegister,
      board => _buildBoard,
      postOpportunity => _buildPostOpportunity,
      _ => _buildWelcome,
    };

    return MaterialPageRoute<void>(
      settings: settings,
      builder: builder,
    );
  }

  /// Navigates to [login]. When [replace] is `true`, swaps the current route
  /// so switching between login and register does not grow the back stack.
  static Future<T?> openLogin<T extends Object?>(
    BuildContext context, {
    bool replace = false,
  }) {
    final navigator = Navigator.of(context);
    return replace
        ? navigator.pushReplacementNamed<T, Object?>(login)
        : navigator.pushNamed<T>(login);
  }

  /// Navigates to [register]. When [replace] is `true`, swaps the current route
  /// so switching between register and login does not grow the back stack.
  static Future<T?> openRegister<T extends Object?>(
    BuildContext context, {
    bool replace = false,
  }) {
    final navigator = Navigator.of(context);
    return replace
        ? navigator.pushReplacementNamed<T, Object?>(register)
        : navigator.pushNamed<T>(register);
  }

  /// Clears the navigation stack and navigates to [board].
  static Future<T?> openBoard<T extends Object?>(BuildContext context) {
    return Navigator.of(context).pushNamedAndRemoveUntil<T>(
      board,
      (route) => false,
    );
  }

  /// Opens [PostOpportunityScreen] and returns the created opportunity, if any.
  static Future<T?> openPostOpportunity<T extends Object?>(
    BuildContext context,
  ) {
    return Navigator.of(context).pushNamed<T>(postOpportunity);
  }

  /// Clears the navigation stack and returns to [welcome].
  static Future<T?> resetToWelcome<T extends Object?>(BuildContext context) {
    return Navigator.of(context).pushNamedAndRemoveUntil<T>(
      welcome,
      (route) => false,
    );
  }

  static void _showAuthError(BuildContext context, String? message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message ?? 'Authentication failed. Please try again.'),
        ),
      );
  }

  static Widget _buildWelcome(BuildContext context) {
    return WelcomeScreen(
      onLogin: () => openLogin(context),
      onRegister: () => openRegister(context),
    );
  }

  static Widget _buildLogin(BuildContext context) {
    return LoginScreen(
      onLoginSubmit: (email, password, rememberMe) async {
        final auth = context.read<AuthProvider>();
        final success = await auth.login(
          email: email,
          password: password,
          rememberMe: rememberMe,
        );
        if (!context.mounted) return;
        if (success) {
          openBoard(context);
        } else {
          _showAuthError(context, auth.errorMessage);
        }
      },
      onNavigateToRegister: () => openRegister(context, replace: true),
      onBack: () {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          resetToWelcome(context);
        }
      },
    );
  }

  static Widget _buildRegister(BuildContext context) {
    return RegisterScreen(
      onRegisterSubmit: (name, email, password) async {
        final auth = context.read<AuthProvider>();
        final success = await auth.register(
          name: name,
          email: email,
          password: password,
        );
        if (!context.mounted) return;
        if (success) {
          openBoard(context);
        } else {
          _showAuthError(context, auth.errorMessage);
        }
      },
      onNavigateToLogin: () => openLogin(context, replace: true),
      onBack: () {
        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
        } else {
          resetToWelcome(context);
        }
      },
    );
  }

  static Widget _buildBoard(BuildContext context) {
    return BoardScreen(
      onLogout: () async {
        await context.read<AuthProvider>().logout();
        if (context.mounted) {
          resetToWelcome(context);
        }
      },
    );
  }

  static Widget _buildPostOpportunity(BuildContext context) {
    return const PostOpportunityScreen();
  }
}
