import 'package:flutter/material.dart';
import 'package:labees/core/network/api_constants.dart';

class ImageHelper {
  // Uploaded files are stored by the backend as ABSOLUTE URLs baked with the
  // API_URL that was active at upload time (…/api/v1/files/serve/<rel>). When
  // the app later runs against a different host, those baked hosts are
  // unreachable and every uploaded image falls back to the broken placeholder.
  // Rewrite the host of any serve URL to the current host so real images load
  // regardless of which host uploaded them. External URLs (e.g. Pexels seed
  // data) pass through untouched.
  static const String _serveMarker = '/api/v1/files/serve/';

  static String getFullImageUrl(String? imagePath) {
    final raw = imagePath?.trim() ?? '';
    if (raw.isEmpty) return '';

    // Legacy rows can contain a local API prefix followed by an external URL.
    // Recover that embedded absolute URL before applying our current host.
    final httpsIndex = raw.indexOf('https://');
    final httpIndex = raw.indexOf('http://');
    final absoluteIndex = [httpsIndex, httpIndex]
        .where((index) => index >= 0)
        .fold<int?>(null, (best, index) {
          if (best == null || index < best) return index;
          return best;
        });
    if (absoluteIndex != null && absoluteIndex > 0) {
      final absolute = raw.substring(absoluteIndex);
      final uri = Uri.tryParse(absolute);
      if (uri != null && uri.hasScheme && uri.host.isNotEmpty) return absolute;
    }

    final markerIndex = raw.indexOf(_serveMarker);
    if (markerIndex != -1) {
      // Re-host any serve URL (absolute with stale host, or a bare relative
      // path) onto the current host.
      return '${ApiConstants.imageBaseUrl}${raw.substring(markerIndex)}';
    }

    if (absoluteIndex == 0) return raw;
    if (raw.startsWith('assets/')) return raw;

    final relativePath = raw.startsWith('/') ? raw : '/$raw';
    debugPrint(
      'Constructing full image URL for path: '
      '${ApiConstants.imageBaseUrl}$relativePath',
    );
    return '${ApiConstants.imageBaseUrl}$relativePath';
  }
}
