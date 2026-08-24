/// Normalises a phone number to carry the Qatar country code (`+974`) before it
/// is sent to the API.
///
/// Mirrors [ImageHelper.getFullImageUrl]: a value that already has a country
/// code is returned unchanged, while a bare local number gets `+974` prefixed.
/// Spaces and hyphens are stripped so the API always receives an E.164-style
/// number.
class PhoneHelper {
  static const String qatarCode = '+974';

  static String withQatarCode(String? phone) {
    if (phone == null) return '';
    final cleaned = phone.trim().replaceAll(RegExp(r'[\s-]'), '');
    if (cleaned.isEmpty) return '';
    // Already a Qatar number.
    if (cleaned.startsWith('+974')) return cleaned;
    if (cleaned.startsWith('974')) return '+$cleaned';
    // Already carries some other country code — leave it as-is.
    if (cleaned.startsWith('+')) return cleaned;
    // Bare local number — prepend the Qatar code.
    return '$qatarCode$cleaned';
  }
}
