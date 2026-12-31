/// Centralized form validation helpers for Volentra authentication flows.
abstract final class Validators {
  static final RegExp _emailPattern = RegExp(
    r'^(?!.*\.\.)[A-Za-z0-9._%+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$',
  );

  static final RegExp _namePattern = RegExp(
    r"^[\p{L}][\p{L}\s'.-]*$",
    unicode: true,
  );

  static final RegExp _uppercasePattern = RegExp(r'[A-Z]');
  static final RegExp _lowercasePattern = RegExp(r'[a-z]');
  static final RegExp _digitPattern = RegExp(r'\d');
  static final RegExp _symbolPattern = RegExp(r'[^A-Za-z0-9]');

  /// Validates a user's full name.
  static String? validateName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your full name.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    if (trimmed.length > 80) {
      return 'Name must be 80 characters or fewer.';
    }
    if (!_namePattern.hasMatch(trimmed)) {
      return 'Use letters, spaces, hyphens, or apostrophes only.';
    }
    return null;
  }

  /// Validates an email address.
  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Enter your email address.';
    }
    if (trimmed.contains(' ')) {
      return 'Email address cannot contain spaces.';
    }
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  /// Validates a newly created password with inline strength requirements.
  static String? validatePassword(String? value, {int minLength = 8}) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Create a password.';
    }
    if (raw.length < minLength) {
      return 'Password must be at least $minLength characters.';
    }
    if (!_uppercasePattern.hasMatch(raw)) {
      return 'Include at least one uppercase letter.';
    }
    if (!_lowercasePattern.hasMatch(raw)) {
      return 'Include at least one lowercase letter.';
    }
    if (!_digitPattern.hasMatch(raw)) {
      return 'Include at least one number.';
    }
    return null;
  }

  /// Validates a login password without enforcing registration complexity rules
  /// on existing accounts.
  static String? validateLoginPassword(String? value, {int minLength = 6}) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Enter your password.';
    }
    if (raw.length < minLength) {
      return 'Password must be at least $minLength characters.';
    }
    return null;
  }

  /// Validates that confirmation input matches [originalPassword].
  static String? validateConfirmPassword(
    String? value,
    String originalPassword,
  ) {
    final raw = value ?? '';
    if (raw.isEmpty) {
      return 'Confirm your password.';
    }
    if (raw != originalPassword) {
      return 'Passwords do not match.';
    }
    return null;
  }

  /// Returns a password strength score from `0` (empty) to `4` (strong).
  static int passwordStrength(String password) {
    if (password.isEmpty) return 0;
    var score = 0;
    if (password.length >= 8) score++;
    if (_uppercasePattern.hasMatch(password) &&
        _lowercasePattern.hasMatch(password)) {
      score++;
    }
    if (_digitPattern.hasMatch(password)) score++;
    if (_symbolPattern.hasMatch(password)) score++;
    return score.clamp(1, 4);
  }

  static bool isValidName(String? value) => validateName(value) == null;

  static bool isValidEmail(String? value) => validateEmail(value) == null;

  static bool isValidPassword(String? value, {int minLength = 8}) =>
      validatePassword(value, minLength: minLength) == null;

  static bool isValidLoginPassword(String? value, {int minLength = 6}) =>
      validateLoginPassword(value, minLength: minLength) == null;

  static bool isValidConfirmPassword(String? value, String originalPassword) =>
      validateConfirmPassword(value, originalPassword) == null;
}
