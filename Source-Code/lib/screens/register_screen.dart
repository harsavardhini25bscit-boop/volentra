import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app-theme.dart';
import '../utils/validators.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';

/// Responsive Material 3 registration screen for Volentra built with reusable
/// [AppTextField] and [AppButton] widgets.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({
    super.key,
    this.onRegisterSubmit,
    this.onNavigateToLogin,
    this.onBack,
  });

  /// Called when all fields pass validation and the user accepts terms.
  final Future<void> Function(
    String name,
    String email,
    String password,
  )? onRegisterSubmit;

  /// Called when the user chooses to return to the login screen.
  final VoidCallback? onNavigateToLogin;

  /// Optional override for the back navigation action.
  final VoidCallback? onBack;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();
  final _confirmPasswordFocusNode = FocusNode();

  bool _acceptedTerms = false;
  bool _showTermsError = false;
  bool _isSubmitting = false;
  String _passwordValue = '';

  bool get _isFormValid =>
      Validators.isValidName(_nameController.text) &&
      Validators.isValidEmail(_emailController.text) &&
      Validators.isValidPassword(_passwordController.text) &&
      Validators.isValidConfirmPassword(
        _confirmPasswordController.text,
        _passwordController.text,
      ) &&
      _acceptedTerms;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(_onFieldChanged);
    _emailController.addListener(_onFieldChanged);
    _passwordController.addListener(_onFieldChanged);
    _confirmPasswordController.addListener(_onFieldChanged);
  }

  void _onFieldChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.removeListener(_onFieldChanged);
    _emailController.removeListener(_onFieldChanged);
    _passwordController.removeListener(_onFieldChanged);
    _confirmPasswordController.removeListener(_onFieldChanged);
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    _confirmPasswordFocusNode.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String? _validateName(String? value) => Validators.validateName(value);

  String? _validateEmail(String? value) => Validators.validateEmail(value);

  String? _validatePassword(String? value) =>
      Validators.validatePassword(value);

  String? _validateConfirmPassword(String? value) =>
      Validators.validateConfirmPassword(value, _passwordController.text);

  Future<void> _handleSubmit() async {
    if (_isSubmitting || !_isFormValid) return;
    FocusScope.of(context).unfocus();

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!_acceptedTerms) {
      setState(() => _showTermsError = true);
    }
    if (!isValid || !_acceptedTerms) return;

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    if (widget.onRegisterSubmit == null) {
      _showMessage('Account created for $name (demo mode).');
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      await widget.onRegisterSubmit!(name, email, password);
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  void _handleLoginNavigation() {
    if (widget.onNavigateToLogin != null) {
      widget.onNavigateToLogin!();
      return;
    }
    if (Navigator.canPop(context)) {
      Navigator.maybePop(context);
      return;
    }
    _showMessage('Log in screen coming soon.');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final textTheme = theme.textTheme;
    final semantic = VolentraSemanticColors.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final canPop = widget.onBack != null || Navigator.canPop(context);

    final passwordStrength = Validators.passwordStrength(_passwordValue);

    final formCard = _RegisterFormCard(
      formKey: _formKey,
      nameController: _nameController,
      emailController: _emailController,
      passwordController: _passwordController,
      confirmPasswordController: _confirmPasswordController,
      emailFocusNode: _emailFocusNode,
      passwordFocusNode: _passwordFocusNode,
      confirmPasswordFocusNode: _confirmPasswordFocusNode,
      passwordStrength: passwordStrength,
      acceptedTerms: _acceptedTerms,
      showTermsError: _showTermsError,
      isSubmitting: _isSubmitting,
      isFormValid: _isFormValid,
      validateName: _validateName,
      validateEmail: _validateEmail,
      validatePassword: _validatePassword,
      validateConfirmPassword: _validateConfirmPassword,
      onPasswordChanged: (value) => setState(() => _passwordValue = value),
      onToggleTerms: (value) {
        final accepted = value ?? false;
        setState(() {
          _acceptedTerms = accepted;
          if (accepted) _showTermsError = false;
        });
      },
      onSubmit: _handleSubmit,
      onNavigateToLogin: _handleLoginNavigation,
      colors: colors,
      textTheme: textTheme,
      semantic: semantic,
      isDark: isDark,
    );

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

              if (isWide) {
                return Row(
                  children: [
                    Expanded(
                      flex: 5,
                      child: _RegisterBrandPanel(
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
                            constraints: const BoxConstraints(maxWidth: 460),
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
                            const SizedBox(height: AppSpacing.md),
                          ],
                          _CompactBrandHeader(
                            colors: colors,
                            textTheme: textTheme,
                          ),
                          const SizedBox(height: AppSpacing.lg),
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

class _CompactBrandHeader extends StatelessWidget {
  const _CompactBrandHeader({
    required this.colors,
    required this.textTheme,
  });

  final ColorScheme colors;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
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
    );
  }
}

class _RegisterBrandPanel extends StatelessWidget {
  const _RegisterBrandPanel({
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
                      Icons.volunteer_activism_rounded,
                      size: 14,
                      color: semantic.successContainer,
                    ),
                    const SizedBox(width: AppSpacing.xs + 2),
                    Text(
                      'Join Your Local Network',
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
                'Step up for faster neighborhood response.',
                style: textTheme.displaySmall?.copyWith(
                  color: Colors.white,
                  height: 1.15,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'Create your responder profile to receive verified alerts, '
                'coordinate tasks with nearby volunteers, and track impact.',
                style: textTheme.bodyLarge?.copyWith(
                  color: Colors.white.withValues(alpha: 0.86),
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BenefitRow(
                icon: Icons.check_circle_outline_rounded,
                text: 'Verified community alerts and updates',
                textTheme: textTheme,
              ),
              const SizedBox(height: AppSpacing.sm),
              _BenefitRow(
                icon: Icons.check_circle_outline_rounded,
                text: 'Private, role-based responder coordination',
                textTheme: textTheme,
              ),
              const SizedBox(height: AppSpacing.sm),
              _BenefitRow(
                icon: Icons.check_circle_outline_rounded,
                text: 'Offline-ready guidance when networks drop',
                textTheme: textTheme,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BenefitRow extends StatelessWidget {
  const _BenefitRow({
    required this.icon,
    required this.text,
    required this.textTheme,
  });

  final IconData icon;
  final String text;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.white),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: textTheme.bodyMedium?.copyWith(
              color: Colors.white.withValues(alpha: 0.92),
            ),
          ),
        ),
      ],
    );
  }
}

class _RegisterFormCard extends StatelessWidget {
  const _RegisterFormCard({
    required this.formKey,
    required this.nameController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.emailFocusNode,
    required this.passwordFocusNode,
    required this.confirmPasswordFocusNode,
    required this.passwordStrength,
    required this.acceptedTerms,
    required this.showTermsError,
    required this.isSubmitting,
    required this.isFormValid,
    required this.validateName,
    required this.validateEmail,
    required this.validatePassword,
    required this.validateConfirmPassword,
    required this.onPasswordChanged,
    required this.onToggleTerms,
    required this.onSubmit,
    required this.onNavigateToLogin,
    required this.colors,
    required this.textTheme,
    required this.semantic,
    required this.isDark,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final FocusNode emailFocusNode;
  final FocusNode passwordFocusNode;
  final FocusNode confirmPasswordFocusNode;
  final int passwordStrength;
  final bool acceptedTerms;
  final bool showTermsError;
  final bool isSubmitting;
  final bool isFormValid;
  final FormFieldValidator<String> validateName;
  final FormFieldValidator<String> validateEmail;
  final FormFieldValidator<String> validatePassword;
  final FormFieldValidator<String> validateConfirmPassword;
  final ValueChanged<String> onPasswordChanged;
  final ValueChanged<bool?> onToggleTerms;
  final VoidCallback onSubmit;
  final VoidCallback onNavigateToLogin;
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
              Text(
                'Create account',
                style: textTheme.headlineMedium?.copyWith(
                  color: colors.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Register to join your local Volentra response team.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),

              // Full name
              AppTextField(
                label: 'Full name',
                hint: 'Asha Verma',
                controller: nameController,
                enabled: !isSubmitting,
                prefixIcon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: validateName,
                onFieldSubmitted: (_) => emailFocusNode.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Email
              AppTextField(
                label: 'Email',
                hint: 'you@community.org',
                controller: emailController,
                focusNode: emailFocusNode,
                enabled: !isSubmitting,
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: validateEmail,
                onFieldSubmitted: (_) => passwordFocusNode.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Password
              AppTextField(
                label: 'Password',
                hint: '8+ chars with upper, lower & number',
                controller: passwordController,
                focusNode: passwordFocusNode,
                enabled: !isSubmitting,
                isPassword: true,
                prefixIcon: Icons.lock_outline_rounded,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: validatePassword,
                onChanged: onPasswordChanged,
                onFieldSubmitted: (_) =>
                    confirmPasswordFocusNode.requestFocus(),
              ),
              if (passwordStrength > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                _PasswordStrengthBar(
                  strength: passwordStrength,
                  colors: colors,
                  textTheme: textTheme,
                  semantic: semantic,
                ),
              ],
              const SizedBox(height: AppSpacing.lg),

              // Confirm password
              AppTextField(
                label: 'Confirm password',
                hint: 'Re-enter your password',
                controller: confirmPasswordController,
                focusNode: confirmPasswordFocusNode,
                enabled: !isSubmitting,
                isPassword: true,
                prefixIcon: Icons.lock_reset_rounded,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                autovalidateMode: AutovalidateMode.onUserInteraction,
                validator: validateConfirmPassword,
                onFieldSubmitted: (_) {
                  if (isFormValid) onSubmit();
                },
              ),
              const SizedBox(height: AppSpacing.md),

              // Terms consent
              InkWell(
                borderRadius: AppRadii.borderSm,
                onTap: isSubmitting ? null : () => onToggleTerms(!acceptedTerms),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Checkbox(
                        value: acceptedTerms,
                        onChanged: isSubmitting ? null : onToggleTerms,
                        visualDensity: VisualDensity.compact,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(
                            'I agree to Volentra community guidelines and '
                            'privacy-first coordination terms.',
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (showTermsError) ...[
                const SizedBox(height: AppSpacing.xs),
                Padding(
                  padding: const EdgeInsets.only(left: AppSpacing.sm),
                  child: Text(
                    'Please accept the community guidelines to register.',
                    style: textTheme.bodySmall?.copyWith(color: colors.error),
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.lg),

              // Primary Register CTA (disabled while invalid or submitting)
              AppButton(
                label: 'Create account',
                icon: Icons.person_add_alt_1_rounded,
                isLoading: isSubmitting,
                onPressed: isFormValid ? onSubmit : null,
              ),
              const SizedBox(height: AppSpacing.lg),

              Row(
                children: [
                  const Expanded(child: Divider()),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                    ),
                    child: Text(
                      'Already registered?',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const Expanded(child: Divider()),
                ],
              ),
              const SizedBox(height: AppSpacing.md),

              AppButton(
                label: 'Log in instead',
                icon: Icons.login_rounded,
                variant: AppButtonVariant.outlined,
                onPressed: isSubmitting ? null : onNavigateToLogin,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PasswordStrengthBar extends StatelessWidget {
  const _PasswordStrengthBar({
    required this.strength,
    required this.colors,
    required this.textTheme,
    required this.semantic,
  });

  final int strength;
  final ColorScheme colors;
  final TextTheme textTheme;
  final VolentraSemanticColors semantic;

  @override
  Widget build(BuildContext context) {
    final (label, activeColor) = switch (strength) {
      1 => ('Weak', semantic.critical),
      2 => ('Fair', semantic.warning),
      3 => ('Good', semantic.info),
      _ => ('Strong', semantic.success),
    };

    return Row(
      children: [
        Expanded(
          child: Row(
            children: List.generate(4, (index) {
              final filled = index < strength;
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: index < 3 ? AppSpacing.xs : 0),
                  decoration: BoxDecoration(
                    color: filled ? activeColor : colors.outlineVariant,
                    borderRadius: AppRadii.borderPill,
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: activeColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
