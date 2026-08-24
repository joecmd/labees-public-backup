class AppRegex {
  static bool isEmailValid(String email) {
    return RegExp(r'^.+@[a-zA-Z]+\.{1}[a-zA-Z]+(\.{0,1}[a-zA-Z]+)$')
        .hasMatch(email);
  }

  static bool isPasswordValid(String password) {
    return RegExp(
            r"^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$")
        .hasMatch(password);
  }

  /// Qatar phone number: 8 local digits starting with 3-7, with an optional
  /// `+974`/`974` country code (an optional space or hyphen separator allowed).
  /// e.g. `33123456`, `+97433123456`, `974 3312 3456`.
  static bool isPhoneNumberValid(String phoneNumber) {
    final normalized = phoneNumber.replaceAll(RegExp(r'\s'), '');
    return RegExp(r'^(\+?974-?)?[3-7][0-9]{7}$').hasMatch(normalized);
  }

  /// Letters (Latin + Arabic), spaces, hyphens and apostrophes; 2+ chars.
  static bool isNameValid(String name) {
    return RegExp(r"^[A-Za-z؀-ۿ][A-Za-z؀-ۿ\s'-]{1,}$")
        .hasMatch(name.trim());
  }

  /// Positive money amount: integer or up to 2 decimal places (e.g. 5, 5.9,
  /// 19.99). Leading zeros allowed; does not accept negatives.
  static bool isPriceValid(String price) {
    return RegExp(r'^\d+(\.\d{1,2})?$').hasMatch(price.trim());
  }

  /// SKU: 3–32 chars, uppercase letters, digits, hyphen or underscore.
  static bool isSkuValid(String sku) {
    return RegExp(r'^[A-Za-z0-9_-]{3,32}$').hasMatch(sku.trim());
  }

  /// Absolute `http`/`https` URL with a non-empty host (e.g. a social link).
  /// Parsed with [Uri] rather than a regex for correctness.
  static bool isUrlValid(String url) {
    final uri = Uri.tryParse(url.trim());
    return uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https') &&
        uri.host.isNotEmpty;
  }

  static bool hasLowerCase(String password) {
    return RegExp(r'^(?=.*[a-z])').hasMatch(password);
  }

  static bool hasUpperCase(String password) {
    return RegExp(r'^(?=.*[A-Z])').hasMatch(password);
  }

  static bool hasNumber(String password) {
    return RegExp(r'^(?=.*?[0-9])').hasMatch(password);
  }

  static bool hasSpecialCharacter(String password) {
    return RegExp(r'^(?=.*?[#?!@$%^&*-])').hasMatch(password);
  }

  static bool hasMinLength(String password) {
    return RegExp(r'^(?=.{8,})').hasMatch(password);
  }
}