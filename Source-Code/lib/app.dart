import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'app-routes.dart';
import 'providers/auth_provider.dart';
import 'providers/opportunities_provider.dart';
import 'screens/auth_gate.dart';
import 'theme/app-theme.dart';

/// Root Volentra application widget configured with persistent startup
/// authentication, user-scoped [OpportunitiesProvider] persistence, Material 3
/// civic-response theming, and named routing.
class VolentraApp extends StatelessWidget {
  const VolentraApp({
    super.key,
    this.authProvider,
    this.opportunitiesProvider,
  });

  /// Optional pre-created [AuthProvider] useful for tests or custom wiring.
  final AuthProvider? authProvider;

  /// Optional pre-created [OpportunitiesProvider] useful for tests.
  final OpportunitiesProvider? opportunitiesProvider;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        if (authProvider != null)
          ChangeNotifierProvider<AuthProvider>.value(value: authProvider!)
        else
          ChangeNotifierProvider<AuthProvider>(
            create: (_) => AuthProvider()..initialize(),
          ),
        if (opportunitiesProvider != null)
          ChangeNotifierProvider<OpportunitiesProvider>.value(
            value: opportunitiesProvider!,
          )
        else
          ChangeNotifierProxyProvider<AuthProvider, OpportunitiesProvider>(
            create: (_) => OpportunitiesProvider(),
            update: (_, auth, opportunities) {
              final provider = opportunities ?? OpportunitiesProvider();
              provider.syncForUser(auth.currentUser?.id);
              return provider;
            },
          ),
      ],
      child: MaterialApp(
        title: 'Volentra',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: ThemeMode.system,
        home: const AuthGate(),
        onGenerateRoute: AppRoutes.onGenerateRoute,
      ),
    );
  }
}
