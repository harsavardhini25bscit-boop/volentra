import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app-theme.dart';
import '../utils/validators.dart';

/// Responsive Material 3 login screen for Volentra with email and password
/// validation, password visibility toggle, and navigation to registration.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    this.onLoginSubmit,
    this.onNavigateToRegister,
    this.onForgotPassword,
    this.onBack,
  });

  /// Called when the form passes validation and the user submits credentials.
  final Future<void> Function(
    String email,
    String password,
    bool rememberMe,
  )? onLoginSubmit;

  /// Called when the user taps the **Register** navigation action.
  final VoidCallback? onNavigateToRegister;

  /// Called when the user taps **Forgot password?**.
  final VoidCallback? onForgotPassword;

  /// Optional override for the back navigation action.
  final VoidCallback? onBack;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isSubmitting = false;

  bool get _isFormValid =>
      Validators.isValidEmail(_emailController.text) &&
      Validators.isValidLoginPassword(_passwordController.text);

  @override
  void initState() {
    super.initState();
    _emailController.addListener(_onFieldChanged);
    _passwordController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _emailController.removeListener(_onFieldChanged);
    _passwordController.removeListener(_onFieldChanged);
    _emailController.dispose();
    _passwordController.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _validateEmail(String? value) => Validators.validateEmail(value);

  String? _validatePassword(String? value) =>
      Validators.validateLoginPassword(value);

  Future<void> _handleSubmit() async {
    if (_isSubmitting || !_isFormValid) return;
    FocusScope.of(context).unfocus();

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (widget.onLoginSubmit == null) {
      _showMessage('Signed in as $email (demo mode).');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await widget.onLoginSubmit!(email, password, _rememberMe);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _handleRegisterNavigation() {
    if (widget.onNavigateToRegister != null) {
      widget.onNavigateToRegister!();
      return;
    }
    _showMessage('Register screen coming soon.');
  }

  void _handleForgotPassword() {
    if (widget.onForgotPassword != null) {
      widget.onForgotPassword!();
      return;
    }
    _showMessage('Password reset coming soon.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final semantic = VolentraSemanticColors.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final canPop = widget.onBack != null || Navigator.canPop(context);

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.45, 1.0],
            colors: [
              isDark
                  ? colors.surfaceContainerLow
                  : colors.primaryContainer.withValues(alpha: 0.34),
              theme.scaffoldBackgroundColor,
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 860;
              final formCard = _LoginFormCard(
                formKey: _formKey,
                emailController: _emailController,
                passwordController: _passwordController,
                passwordFocusNode: _passwordFocusNode,
                obscurePassword: _obscurePassword,
                rememberMe: _rememberMe,
                isSubmitting: _isSubmitting,
                isFormValid: _isFormValid,
                showCompactHeader: !isWide,
                validateEmail: _validateEmail,
                validatePassword: _validatePassword,
                onTogglePasswordVisibility: () {
                  setState(() => _obscurePassword = !_obscurePassword);
                },
                onToggleRememberMe: (value) {
                  setState(() => _rememberMe = value ?? false);
                },
                onForgotPassword: _handleForgotPassword,
                onSubmit: _handleSubmit,
                onRegister: _handleRegisterNavigation,
                colors: colors,
                textTheme: textTheme,
                semantic: semantic,
                isDark: isDark,
              );

              if (isWide) {
                return Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: _WideBrandPanel(
                        colors: colors,
                        textTheme: textTheme,
                        semantic: semantic,
                        isDark: isDark,
                        onBack: canPop
                            ? (widget.onBack ??
                                () => Navigator.maybePop(context))
                            : null,
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: Center(
                        child: SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.xxxl,
                            vertical: AppSpacing.xxl,
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 440),
                            child: formCard,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              }

              return SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.xl,
                  vertical: AppSpacing.lg,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: math.max(
                      0,
                      constraints.maxHeight - (AppSpacing.lg * 2),
                    ),
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (canPop) ...[
                            Align(
                              alignment: Alignment.centerLeft,
                              child: IconButton.outlined(
                                onPressed: widget.onBack ??
                                    () => Navigator.maybePop(context),
                                tooltip: 'Back',
                                icon: const Icon(Icons.arrow_back_rounded),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.lg),
                          ],
                          formCard,
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _WideBrandPanel extends StatelessWidget {
  const _WideBrandPanel({
    required this.colors,
    required this.textTheme,
    required this.semantic,
    required this.isDark,
    this.onBack,
  });

  final ColorScheme colors;
  final TextTheme textTheme;
  final VolentraSemanticColors semantic;
  final bool isDark;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.xxxl),
      decoration: BoxDecoration(
        borderRadius: AppRadii.borderXxl,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [const Color(0xFF133A52), const Color(0xFF0A4F4A)]
              : [colors.primary, colors.secondary],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              if (onBack != null) ...[
                IconButton(
                  onPressed: onBack,
                  tooltip: 'Back',
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white.withValues(alpha: 0.14),
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const SizedBox(width: AppSpacing.md),
              ],
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: AppRadii.borderMd,
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.28),
                  ),
                ),
                child: const Icon(
                  Icons.shield_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Volentra',
                    style: textTheme.titleLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Civic Response Network',
                    style: textTheme.labelSmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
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
                      'Responder Access',
                      style: textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Welcome back to coordinated civic care.',
                style: textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Sign in to review active alerts, check in with local '
                'response teams, and update community field reports.',
                style: textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.86),
                ),
              ),
            ],
          ),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              _PanelFeatureChip(
                icon: Icons.bolt_rounded,
                label: 'Live dispatch',
                textTheme: textTheme,
              ),
              _PanelFeatureChip(
                icon: Icons.groups_rounded,
                label: 'Verified teams',
                textTheme: textTheme,
              ),
              _PanelFeatureChip(
                icon: Icons.lock_rounded,
                label: 'Privacy-first',
                textTheme: textTheme,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PanelFeatureChip extends StatelessWidget {
  const _PanelFeatureChip({
    required this.icon,
    required this.label,
    required this.textTheme,
  });

  final IconData icon;
  final String label;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: AppRadii.borderPill,
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: Colors.white),
          const SizedBox(width: AppSpacing.xs + 2),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _LoginFormCard extends StatelessWidget {
  const _LoginFormCard({
    required this.formKey,
    required this.emailController,
    required this.passwordController,
    required this.passwordFocusNode,
    required this.obscurePassword,
    required this.rememberMe,
    required this.isSubmitting,
    required this.isFormValid,
    required this.showCompactHeader,
    required this.validateEmail,
    required this.validatePassword,
    required this.onTogglePasswordVisibility,
    required this.onToggleRememberMe,
    required this.onForgotPassword,
    required this.onSubmit,
    required this.onRegister,
    required this.colors,
    required this.textTheme,
    required this.semantic,
    required this.isDark,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode passwordFocusNode;
  final bool obscurePassword;
  final bool rememberMe;
  final bool isSubmitting;
  final bool isFormValid;
  final bool showCompactHeader;
  final FormFieldValidator<String> validateEmail;
  final FormFieldValidator<String> validatePassword;
  final VoidCallback onTogglePasswordVisibility;
  final ValueChanged<bool?> onToggleRememberMe;
  final VoidCallback onForgotPassword;
  final VoidCallback onSubmit;
  final VoidCallback onRegister;
  final ColorScheme colors;
  final TextTheme textTheme;
  final VolentraSemanticColors semantic;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final cardSurface = isDark
        ? colors.surfaceContainerLow
        : colors.surfaceContainerLowest;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xxl),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: AppRadii.borderXl,
        border: Border.all(color: colors.outlineVariant),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: colors.primary.withValues(alpha: 0.06),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: AutofillGroup(
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showCompactHeader) ...[
                Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [colors.primary, colors.secondary],
                        ),
                        borderRadius: AppRadii.borderMd,
                      ),
                      child: const Icon(
                        Icons.shield_rounded,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Volentra',
                          style: textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          'Civic Response Network',
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
              ],
              Text(
                'Log in',
                style: textTheme.headlineMedium?.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Enter your account credentials to continue.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),

              // Email field
              TextFormField(
                controller: emailController,
                enabled: !isSubmitting,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                enableSuggestions: true,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: validateEmail,
                onFieldSubmitted: (_) => passwordFocusNode.requestFocus(),
                decoration: const InputDecoration(
                  labelText: 'Email',
                  hintText: 'you@community.org',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Password field with visibility toggle
              TextFormField(
                controller: passwordController,
                focusNode: passwordFocusNode,
                enabled: !isSubmitting,
                obscureText: obscurePassword,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: validatePassword,
                onFieldSubmitted: (_) {
                  if (isFormValid) onSubmit();
                },
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'Enter your password',
                  prefixIcon: const Icon(Icons.lock_outline_rounded),
                  suffixIcon: IconButton(
                    onPressed: isSubmitting ? null : onTogglePasswordVisibility,
                    tooltip:
                        obscurePassword ? 'Show password' : 'Hide password',
                    icon: Icon(
                      obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),

              // Keep signed in + Forgot password row
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.xs,
                children: [
                  InkWell(
                    borderRadius: AppRadii.borderSm,
                    onTap: isSubmitting
                        ? null
                        : () => onToggleRememberMe(!rememberMe),
                    child: Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.xs),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Checkbox(
                            value: rememberMe,
                            onChanged: isSubmitting ? null : onToggleRememberMe,
                            visualDensity: VisualDensity.compact,
                          ),
                          Text(
                            'Keep me signed in',
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onSurface,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: isSubmitting ? null : onForgotPassword,
                    child: const Text('Forgot password?'),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),

              // Submit button (disabled while invalid or submitting)
              FilledButton(
                onPressed: (!isSubmitting && isFormValid) ? onSubmit : null,
                child: isSubmitting
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: colors.onPrimary,
                        ),
                      )
                    : const Text('Log in'),
              ),
              const SizedBox(height: AppSpacing.xl),

              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Text(
                      'New to Volentra?',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              // Register navigation action
              OutlinedButton.icon(
                onPressed: isSubmitting ? null : onRegister,
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: const Text('Create an account (Register)'),
              ),
              const SizedBox(height: AppSpacing.lg),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.verified_user_outlined,
                    size: 14,
                    color: semantic.success,
                  ),
                  const SizedBox(width: AppSpacing.xs + 2),
                  Flexible(
                    child: Text(
                      'Protected civic access · Encrypted session',
                      textAlign: TextAlign.center,
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
