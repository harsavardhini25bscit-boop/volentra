import 'package:material_ui/material_ui.dart';

import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/welcome_screen.dart';

/// Centralized named route definitions and navigation helpers for Volentra's
/// welcome and authentication flow.
abstract final class AppRoutes {
  static const String welcome = '/';
  static const String login = '/login';
  static const String register = '/register';

  /// Default entry route for the Volentra auth flow.
  static const String initialRoute = welcome;

  /// Named route table suitable for `MaterialApp.routes`.
  static Map<String, WidgetBuilder> get routes => <String, WidgetBuilder>{
        welcome: _buildWelcome,
        login: _buildLogin,
        register: _buildRegister,
      };

  /// Route generator with a safe fallback to [WelcomeScreen] for unknown paths.
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    final builder = routes[settings.name] ?? _buildWelcome;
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

  /// Clears the navigation stack and returns to [welcome].
  static Future<T?> resetToWelcome<T extends Object?>(BuildContext context) {
    return Navigator.of(context).pushNamedAndRemoveUntil<T>(
      welcome,
      (route) => false,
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
}
