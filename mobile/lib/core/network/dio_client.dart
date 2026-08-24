import 'package:dio/dio.dart';
import 'package:labees/core/helpers/constants.dart';
import 'package:labees/core/helpers/extensions.dart';
import 'package:labees/core/helpers/shared_pref_helper.dart';
import 'package:labees/core/network/api_constants.dart';
import 'package:labees/core/routing/app_router.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

class DioClient {
  /// private constructor as I don't want to allow creating an instance of this class
  DioClient._();

  // only private instance that will be used and returned by the functions
  static Dio? _dio;

  static Dio getDio() {
    Duration timeOut = const Duration(seconds: 30);

    if (_dio == null) {
      _dio = Dio();
      _dio!
        // Set base URL at runtime so it honours ApiConstants.baseUrl (API_HOST
        // dart-define). Retrofit freezes the @RestApi(baseUrl:) literal into
        // each *.g.dart at codegen time, so without this the staging URL wins.
        ..options.baseUrl = ApiConstants.baseUrl
        ..options.connectTimeout = timeOut
        ..options.receiveTimeout = timeOut
        ..options.sendTimeout = timeOut;
      addDioInterceptor();
      addDioHeaders();
      addDioParameter();
      return _dio!;
    } else {
      return _dio!;
    }
  }

  static void addDioHeaders() async {
    _dio?.options.headers = {
      'Accept': 'application/json',
      'Authorization':
          'Bearer ${await SharedPrefHelper.getSecuredString(SharedPrefKeys.userToken)}',
      'Accept-Language': await SharedPrefHelper.getString(
        SharedPrefKeys.easyLocalizationSavedLocale,
      ),
    };
  }

  static void addDioParameter() async {
    _dio?.options.queryParameters = {"localized": true};
  }

  static void changeLanguage(String languageCode) {
    _dio?.options.headers['Accept-Language'] = languageCode;
  }

  static void setTokenIntoHeaderAfterLogin(String token) {
    _dio?.options.headers = {'Authorization': 'Bearer $token'};
  }

  static void addDioInterceptor() {
    _dio?.interceptors.add(
      PrettyDioLogger(
        requestBody: true,
        requestHeader: true,
        responseHeader: true,
      ),
    );

    // 401 handler. Guest-first (Stage 2.5): a guest has no token, so a 401 is
    // NOT an expired session — do not wipe storage or force a login wall (that
    // was the old hostile behavior). Only clear + reset when a token actually
    // existed (a real expired/invalid session), and land on the app (guests can
    // keep browsing) rather than a forced LoginRoute.
    _dio?.interceptors.add(
      InterceptorsWrapper(
        onError: (DioException error, ErrorInterceptorHandler handler) async {
          if (error.response?.statusCode == 401) {
            final token = await SharedPrefHelper.getSecuredString(
              SharedPrefKeys.userToken,
            );
            if (!token.isNullOrEmpty()) {
              // Real expired session — clear and drop to the (guest) app shell.
              await SharedPrefHelper.clearAllSecuredData();
              await SharedPrefHelper.clearAllData();
              appRouter.replaceAll([const BottomNavigationBarRoute()]);
            }
            // Guest 401: let the caller handle it (e.g. show the sign-in nudge).
          }
          handler.next(error);
        },
      ),
    );
  }
}
