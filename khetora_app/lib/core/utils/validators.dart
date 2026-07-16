class FormValidators {
  FormValidators._();

  static String? required(String? value, {String message = 'This field is required'}) {
    if (value == null || value.trim().isEmpty) return message;
    return null;
  }

  static String? phoneNumber(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter your mobile number';
    final digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10 || !'6789'.contains(digits[0])) {
      return 'Enter a valid 10-digit mobile number';
    }
    return null;
  }

  static String? otp(String? value) {
    if (value == null || value.trim().length != 6) return 'Enter the 6-digit OTP';
    return null;
  }

  static String? positiveNumber(String? value, {String message = 'Enter a valid amount'}) {
    if (value == null || value.trim().isEmpty) return message;
    final parsed = double.tryParse(value);
    if (parsed == null || parsed <= 0) return message;
    return null;
  }
}
