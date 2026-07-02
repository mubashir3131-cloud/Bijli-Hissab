// lib/core/utils/validators.dart

class Validators {
  Validators._();

  /// Validates meter reading input
  static String? readingValue(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a reading value';
    }
    final v = double.tryParse(value.trim());
    if (v == null) return 'Please enter a valid number';
    if (v < 0) return 'Reading cannot be negative';
    if (v > 9999999) return 'Reading seems too high — please check';
    return null;
  }

  /// Email validation
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email address';
    }
    final regex = RegExp(r'^[\w\-\.]+@([\w\-]+\.)+[\w\-]{2,4}$');
    if (!regex.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  /// Password validation
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Please enter a password';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  /// Meter name validation
  static String? meterName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a name for this meter';
    }
    if (value.trim().length > 30) {
      return 'Name must be 30 characters or less';
    }
    return null;
  }

  /// Optional positive number (for FPA/QTA)
  static String? optionalPositiveNumber(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final v = double.tryParse(value.trim());
    if (v == null) return 'Please enter a valid number';
    return null;
  }
}
