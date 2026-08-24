class ApiConstants {
  // Default (staging) host. Override at run time to point at a locally-running
  // backend, e.g. running the dashboard in Chrome on the same PC as the API:
  //   flutter run -d chrome --dart-define=API_HOST=http://localhost:3001
  // The value must be the host root (no trailing slash, no /api/v1).
  static const String _stagingHost =
      "https://labees-api-ckrrjnwmfq-ww.a.run.app";

  static const String _host =
      String.fromEnvironment('API_HOST', defaultValue: _stagingHost);

  static const String baseUrl = "$_host/api/v1";
  static const String imageBaseUrl = "$_host/";
}
