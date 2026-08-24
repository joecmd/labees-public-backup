class ApiConstants {
  // Shared launch API used by both the mobile app and labees.qa. Keeping one
  // default host prevents products, brands, stock and orders from diverging
  // between storefronts. Override at run time to point at a locally-running
  // backend, e.g. testing on a physical phone over the same Wi-Fi:
  //   flutter run --dart-define=API_HOST=http://192.168.100.144:3001
  // The value must be the host root (no trailing slash, no /api/v1).
  static const String _launchHost =
      "https://labees-api-ckrrjnwmfq-ww.a.run.app";

  static const String _host =
      String.fromEnvironment('API_HOST', defaultValue: _launchHost);

  static const String baseUrl = "$_host/api/v1";
  static const String imageBaseUrl = _host;
}
