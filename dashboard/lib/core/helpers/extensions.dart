import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:labees_dashboard/core/helpers/app_regex.dart';
import 'package:labees_dashboard/core/network/models/brand_name_model.dart';

extension StringExtension on String? {
  bool isNullOrEmpty() => this == null || this == "";
}

extension SafeNavExtension on BuildContext {
  /// Pops the current route if there's something to pop; otherwise navigates
  /// to [fallback]. Use on screens that may have been reached via
  /// `context.go(...)` — which replaces the stack, leaving nothing to pop —
  /// so a plain `context.pop()` would throw `GoError: nothing to pop`.
  void popOrGo(String fallback) => canPop() ? pop() : go(fallback);
}

extension BrandNameLocalization on BrandName? {
  /// Picks the locale-appropriate name from a bilingual `{en, ar}` object,
  /// falling back to the other language when the active one is missing.
  String? displayName(String languageCode) {
    final value = this;
    if (value == null) return null;
    final primary = languageCode == 'ar' ? value.ar?.name : value.en?.name;
    return primary?.isNotEmpty == true
        ? primary
        : (value.en?.name ?? value.ar?.name);
  }
}

/// Normalizes a pasted website or Google Maps link for API fields that require
/// an absolute HTTP(S) URL. Vendors commonly paste `maps.google.com/...`
/// without the protocol, which browsers understand but the API correctly
/// rejects as an invalid URL.
String? normalizeHttpUrl(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty || trimmed.contains(RegExp(r'\s'))) return null;

  final candidate = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(trimmed)
      ? trimmed
      : 'https://$trimmed';
  return AppRegex.isUrlValid(candidate) ? candidate : null;
}

/// Formats all dashboard monetary values in the platform currency.
String formatQar(num value) => 'QAR ${value.toStringAsFixed(2)}';

/// Derives a social platform identifier from a URL's host.
///
/// Maps known hosts (instagram/tiktok/facebook/twitter/snapchat/youtube/
/// linkedin) to their platform key; returns `'other'` for anything
/// unrecognised or unparsable. Mirrors the `socialLinks[].platform` contract
/// value in [contracts/brands.md].
String socialPlatformFromUrl(String url) {
  final host = Uri.tryParse(url.trim())?.host.toLowerCase() ?? '';
  if (host.isEmpty) return 'other';

  const platformsByHostPart = <String, String>{
    'instagram': 'instagram',
    'tiktok': 'tiktok',
    'facebook': 'facebook',
    'fb.com': 'facebook',
    'fb.me': 'facebook',
    'twitter': 'twitter',
    'x.com': 'twitter',
    'snapchat': 'snapchat',
    'youtube': 'youtube',
    'youtu.be': 'youtube',
    'linkedin': 'linkedin',
  };

  for (final entry in platformsByHostPart.entries) {
    if (host.contains(entry.key)) return entry.value;
  }
  return 'other';
}
