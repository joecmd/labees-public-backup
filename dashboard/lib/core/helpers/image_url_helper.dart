import 'package:flutter/material.dart';
import 'package:labees_dashboard/core/network/api_constants.dart';

class ImageHelper {
  static String getFullImageUrl(String? imagePath) {
    final raw = imagePath?.trim();
    if (raw == null || raw.isEmpty) {
      return ''; // Return empty string or a placeholder URL if needed
    }

    // Uploaded files used to be returned with the old Firebase/legacy API
    // host. The file path is still valid on the current Cloud Run API, so
    // rewrite only that path while leaving third-party catalog URLs alone.
    final parsed = Uri.tryParse(raw);
    if (parsed != null && parsed.path.contains('/api/v1/files/serve/')) {
      final path = parsed.path.startsWith('/')
          ? parsed.path.substring(1)
          : parsed.path;
      final query = parsed.hasQuery ? '?${parsed.query}' : '';
      return '${ApiConstants.imageBaseUrl}$path$query';
    }

    if (raw.startsWith('http')) {
      return raw; // Already a full URL
    }

    final path = raw.startsWith('/') ? raw.substring(1) : raw;
    debugPrint(
      'Constructing full image URL for path: ${ApiConstants.imageBaseUrl}$path',
    );
    return '${ApiConstants.imageBaseUrl}$path';
  }

  static String? getNullableImageUrl(String? imagePath) {
    final url = getFullImageUrl(imagePath);
    return url.isEmpty ? null : url;
  }
}
