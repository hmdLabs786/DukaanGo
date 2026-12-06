/// Form validation helpers tailored for Pakistani user input.
class Validators {
  Validators._();

  static final RegExp _pakistaniPhoneRegex = RegExp(
    r'^(?:\+92|92|0)?3\d{2}-?\d{7}$',
  );

  static final RegExp _emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  /// Validates Pakistani mobile numbers:
  /// `03XXXXXXXXX`, `03XX-XXXXXXX`, `+923XXXXXXXXX`, `923XXXXXXXXX`.
  static String? validatePakistaniPhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Mobile number is required';
    }
    final normalized = trimmed.replaceAll(' ', '');
    if (!_pakistaniPhoneRegex.hasMatch(normalized)) {
      return 'Enter a valid Pakistani mobile number (e.g., 0300-1234567 or +923001234567)';
    }
    return null;
  }

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Email address is required';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }
}
