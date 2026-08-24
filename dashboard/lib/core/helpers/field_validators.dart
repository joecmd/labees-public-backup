import 'package:easy_localization/easy_localization.dart';
import 'package:labees_dashboard/core/helpers/app_regex.dart';

/// Shared form-field validators used across feature edit/create forms.
///
/// Patterns are sourced from [AppRegex] (Constitution VIII) — no inline regex.
/// Messages are localized via `easy_localization` (`assets/langs/*.json`).
/// Promoted to core so products / store / details forms can reuse them.
class AddUserFieldValidators {
  const AddUserFieldValidators._();

  static String? required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'validators.required'.tr(namedArgs: {'field': label});
    }
    return null;
  }

  /// Person name: required + [AppRegex.isNameValid] (Latin/Arabic letters,
  /// spaces, hyphens, apostrophes; 2+ chars).
  static String? name(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return 'validators.required'.tr(namedArgs: {'field': label});
    }
    if (!AppRegex.isNameValid(value.trim())) {
      return 'validators.nameInvalid'.tr();
    }
    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'validators.emailRequired'.tr();
    }
    if (!AppRegex.isEmailValid(value.trim())) {
      return 'validators.emailInvalid'.tr();
    }
    return null;
  }

  /// Phone is required and validated against the Qatar pattern in
  /// [AppRegex.isPhoneNumberValid].
  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'validators.phoneRequired'.tr();
    }
    if (!AppRegex.isPhoneNumberValid(value.trim())) {
      return 'validators.phoneInvalid'.tr();
    }
    return null;
  }

  /// Password is required and validated against [AppRegex.isPasswordValid]
  /// (lowercase + uppercase + digit + special char, min 8).
  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'validators.passwordRequired'.tr();
    if (!AppRegex.isPasswordValid(value)) {
      return 'validators.passwordInvalid'.tr();
    }
    return null;
  }

  /// Optional email: an empty value is allowed (the field is not required), but
  /// a non-empty value must be a valid email format. Use for optional contact
  /// emails (e.g. brand `contact.email`).
  static String? optionalEmail(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!AppRegex.isEmailValid(value.trim())) {
      return 'validators.emailInvalid'.tr();
    }
    return null;
  }

  /// Optional URL: an empty value is allowed, but a non-empty value must be a
  /// valid `http`/`https` URL. Use for optional social/location links where the
  /// contract requires `socialLinks[].url` to be a valid URL.
  static String? optionalUrl(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    if (!AppRegex.isUrlValid(value.trim())) {
      return 'validators.urlInvalid'.tr();
    }
    return null;
  }

  /// Validates that a numeric/price field is present and parses to a positive number.
  static String? price(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'validators.priceRequired'.tr();
    }
    final parsed = double.tryParse(value.trim());
    if (parsed == null || parsed <= 0) return 'validators.priceInvalid'.tr();
    return null;
  }
}
