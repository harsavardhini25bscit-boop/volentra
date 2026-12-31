import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app-routes.dart';
import 'providers/auth_provider.dart';
import 'screens/auth_gate.dart';
import 'theme/app-theme.dart';

/// Root Volentra application widget configured with persistent startup
/// authentication, Material 3 civic-response theming, and named routing.
class VolentraApp extends StatelessWidget {
  const VolentraApp({
    super.key,
    this.authProvider,
  });

  /// Optional pre-created [AuthProvider] useful for tests or custom wiring.
  final AuthProvider? authProvider;

  @override
  Widget build(BuildContext context) {
    final materialApp = MaterialApp(
      title: 'Volentra',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const AuthGate(),
      onGenerateRoute: AppRoutes.onGenerateRoute,
    );

    if (authProvider != null) {
      return ChangeNotifierProvider<AuthProvider>.value(
        value: authProvider!,
        child: materialApp,
      );
    }

    return ChangeNotifierProvider<AuthProvider>(
      create: (_) => AuthProvider()..initialize(),
      child: materialApp,
    );
  }
}
