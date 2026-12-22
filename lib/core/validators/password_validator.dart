class PasswordValidator {
  PasswordValidator._();

  static String? validate(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password.';
    }

    if (value.length < 8) {
      return 'Password must contain at least 8 characters.';
    }

    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Add at least one uppercase letter (A-Z).';
    }

    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Add at least one lowercase letter (a-z).';
    }

    if (!RegExp(r'[0-9]').hasMatch(value)) {
      return 'Add at least one number (0-9).';
    }

    const symbols = r'''!@#$%^&*()<>.,؟":;'[]{}\/|_+-=~`?''';

    final hasSymbol = value.runes.any(
      (rune) => symbols.contains(String.fromCharCode(rune)),
    );

    if (!hasSymbol) {
      return 'Add at least one symbol, such as ! @ # or %.';
    }

    return null;
  }
}
