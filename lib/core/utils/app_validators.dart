/// Centralised, reusable validator functions for all form fields.
///
/// Each function returns `null` on valid input, or a human-readable
/// error string on failure — compatible with Flutter's [FormField.validator].
class AppValidators {
  AppValidators._();

  // ── Email ──────────────────────────────────────────────────────────────────
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email is required.';
    }
    final re = RegExp(r'^[a-zA-Z0-9._%+\-]+@[a-zA-Z0-9.\-]+\.[a-zA-Z]{2,}$');
    if (!re.hasMatch(value.trim())) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  // ── Password ───────────────────────────────────────────────────────────────
  /// Strict password: ≥8 chars, upper, lower, digit, special character.
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Password is required.';
    if (value.length < 8) return 'Password must be at least 8 characters.';
    if (!RegExp(r'(?=.*[a-z])').hasMatch(value)) {
      return 'Must contain at least one lowercase letter.';
    }
    if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) {
      return 'Must contain at least one uppercase letter.';
    }
    if (!RegExp(r'(?=.*\d)').hasMatch(value)) {
      return 'Must contain at least one number.';
    }
    if (!RegExp(r'(?=.*[@$!%*?&])').hasMatch(value)) {
      return 'Must contain at least one special character (@\$!%*?&).';
    }
    return null;
  }

  /// Returns `0.0`–`1.0` strength score for a real-time strength bar.
  static double passwordStrength(String value) {
    double s = 0;
    if (value.length >= 8) s += 0.25;
    if (RegExp(r'[A-Z]').hasMatch(value)) s += 0.25;
    if (RegExp(r'\d').hasMatch(value)) s += 0.25;
    if (RegExp(r'[@$!%*?&]').hasMatch(value)) s += 0.25;
    return s;
  }

  // ── Confirm Password ───────────────────────────────────────────────────────
  static String? confirmPassword(String? value, String original) {
    if (value == null || value.isEmpty) return 'Please confirm your password.';
    if (value != original) return 'Passwords do not match.';
    return null;
  }

  // ── Full Name ──────────────────────────────────────────────────────────────
  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Full name is required.';
    if (value.trim().length < 2) return 'Name must be at least 2 characters.';
    return null;
  }

  // ── Phone Number ───────────────────────────────────────────────────────────
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phone number is required.';
    }
    // Accepts digits (and optional leading +), length 5-15
    if (!RegExp(r'^\+?[0-9]{5,15}$').hasMatch(value.trim())) {
      return 'Enter a valid phone number.';
    }
    return null;
  }

  // ── Date of Birth parts ────────────────────────────────────────────────────
  static String? dobMonth(String? v) {
    final n = int.tryParse(v ?? '');
    if (n == null || n < 1 || n > 12) return 'Invalid month (1-12).';
    return null;
  }

  static String? dobDay(String? v) {
    final n = int.tryParse(v ?? '');
    if (n == null || n < 1 || n > 31) return 'Invalid day (1-31).';
    return null;
  }

  static String? dobYear(String? v) {
    final n = int.tryParse(v ?? '');
    if (n == null) return 'Invalid year.';
    final now = DateTime.now().year;
    if (n < 1900 || n > now - 13) return 'Age must be at least 13.';
    return null;
  }

  // ── Required generic ──────────────────────────────────────────────────────
  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }

  /// Validates a nullable selection (dropdown / radio group).
  static String? requiredSelection<T>(T? value, {String fieldName = 'Selection'}) {
    if (value == null) return '$fieldName is required.';
    return null;
  }

  // ── Weight / Height (positive numeric) ────────────────────────────────────
  static String? positiveNumber(String? value, {String fieldName = 'Value'}) {
    if (value == null || value.trim().isEmpty) return '$fieldName is required.';
    final n = double.tryParse(value.trim());
    if (n == null || n <= 0) return '$fieldName must be a positive number.';
    return null;
  }
}
