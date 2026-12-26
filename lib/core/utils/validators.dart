abstract final class Validators {
  static bool isValidEmail(String value) {
    final trimmed = value.trim();
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmed);
  }

  static bool isValidPhone(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    return digits.length >= 10 && digits.length <= 15;
  }

  static bool isValidVin(String value) {
    final normalized = value.trim().toUpperCase();
    return normalized.length == 17 &&
        RegExp(r'^[A-HJ-NPR-Z0-9]{17}$').hasMatch(normalized);
  }

  static bool isValidYear(int year) {
    final currentYear = DateTime.now().year + 1;
    return year >= 1980 && year <= currentYear;
  }

  static bool isStrongPassword(String value) {
    if (value.length < 8) return false;
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(value);
    final hasDigit = RegExp(r'\d').hasMatch(value);
    return hasLetter && hasDigit;
  }

  static bool isValidOtp(String value) => RegExp(r'^\d{6}$').hasMatch(value.trim());
}
