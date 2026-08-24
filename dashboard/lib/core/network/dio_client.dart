import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:pretty_dio_logger/pretty_dio_logger.dart';

import '../helpers/constants.dart';
import '../helpers/shared_pref_helper.dart';
import 'api_constants.dart';

class DioClient {
  /// private constructor as I don't want to allow creating an instance of this class
  DioClient._();

  // only private instance that will be used and returned by the functions
  static Dio? _dio;

  static Dio getDio() {
    if (_dio == null) {
      _dio = Dio();
      _dio!
        // Set the base URL at runtime so it honours ApiConstants.baseUrl
        // (which reads the API_HOST dart-define). Retrofit bakes the
        // @RestApi(baseUrl:) literal into each *.g.dart at codegen time, so
        // without this the generated staging URL would always win.
        ..options.baseUrl = ApiConstants.baseUrl
        ..options.connectTimeout = const Duration(seconds: 10)
        ..options.receiveTimeout = const Duration(seconds: 15);
      addDioInterceptor();
      addDioHeaders();
      addDioParameter();
      addAuthInterceptor();
      return _dio!;
    } else {
      return _dio!;
    }
  }

  static void addDioHeaders() {
    _dio?.options.headers = {
      'Accept': 'application/json',
      // API responses are user-specific; do not let the browser revalidate
      // them into a body-less 304 that Dio cannot deserialize.
      'Cache-Control': 'no-cache',
      'Pragma': 'no-cache',
    };
  }

  static void addDioParameter() {
    _dio?.options.queryParameters = {'localized': true};
  }

  static void addAuthInterceptor() {
    _dio?.interceptors.add(
      QueuedInterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await SharedPrefHelper.getSecuredString(
            SharedPrefKeys.userToken,
          );
          if (token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          final locale = await SharedPrefHelper.getString(
            SharedPrefKeys.easyLocalizationSavedLocale,
          );
          if (locale.isNotEmpty) {
            options.headers['Accept-Language'] = locale;
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            await SharedPrefHelper.clearAllSecuredData();
            GetIt.instance<GoRouter>().go('/login');
          }
          handler.next(error);
        },
      ),
    );
  }

  static void addDioInterceptor() {
    _dio?.interceptors.add(
      PrettyDioLogger(
        requestBody: true,
        requestHeader: true,
        responseHeader: true,
      ),
    );
  }

  static void changeLanguage(String languageCode) {
    _dio?.options.headers['Accept-Language'] = languageCode;
  }

  static void setTokenIntoHeaderAfterLogin(String token) {
    _dio?.options.headers['Authorization'] = 'Bearer $token';
  }
}
