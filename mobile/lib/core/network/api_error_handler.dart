import 'package:dio/dio.dart';
import 'api_error_model.dart';

// TODO: I will refactor this
enum DataSource {
  noContent,
  badRequest,
  forbidden,
  unauthorized,
  notFound,
  internalServerError,
  connectTimeout,
  cancel,
  receiveTimeout,
  sendTimeout,
  cacheError,
  noInternetConnection,
  // API_LOGIC_ERROR,
  general,
}

class ResponseCode {
  static const int success = 200; // success with data
  static const int noContent = 201; // success with no data (no content)
  static const int badRequest = 400; // failure, API rejected request
  static const int unauthorized = 401; // failure, user is not authorised
  static const int forbidden = 403; //  failure, API rejected request
  static const int internalServerError = 500; // failure, crash in server side
  static const int notFound = 404; // failure, not found
  static const int apiLogicError = 422; // API , lOGIC ERROR

  // local status code
  static const int connectTimeout = -1;
  static const int cancel = -2;
  static const int receiveTimeout = -3;
  static const int sendTimeout = -4;
  static const int cacheError = -5;
  static const int noInternetConnection = -6;
  static const int general = -7;
}

class ResponseMessage {
  static const String noContent =
      ApiErrors.noContent; // success with no data (no content)
  static const String badRequest =
      ApiErrors.badRequestError; // failure, API rejected request
  static const String unauthorized =
      ApiErrors.unauthorizedError; // failure, user is not authorised
  static const String forbidden =
      ApiErrors.forbiddenError; //  failure, API rejected request
  static const String internalServerError =
      ApiErrors.internalServerError; // failure, crash in server side
  static const String notFound =
      ApiErrors.notFoundError; // failure, crash in server side

  // local status code
  static String connectTimeout = ApiErrors.timeoutError;
  static String cancel = ApiErrors.defaultError;
  static String receiveTimeout = ApiErrors.timeoutError;
  static String sendTimeout = ApiErrors.timeoutError;
  static String cacheError = ApiErrors.cacheError;
  static String noInternetConnection = ApiErrors.noInternetError;
  static String general = ApiErrors.defaultError;
}

class ApiErrors {
  static const String badRequestError = "badRequestError";
  static const String noContent = "noContent";
  static const String forbiddenError = "forbiddenError";
  static const String unauthorizedError = "unauthorizedError";
  static const String notFoundError = "notFoundError";
  static const String conflictError = "conflictError";
  static const String internalServerError = "internalServerError";
  static const String unknownError = "unknownError";
  static const String timeoutError = "timeoutError";
  static const String defaultError = "defaultError";
  static const String cacheError = "cacheError";
  static const String noInternetError = "noInternetError";
  static const String loadingMessage = "loading_message";
  static const String retryAgainMessage = "retry_again_message";
  static const String ok = "Ok";
}

extension DataSourceExtension on DataSource {
  ApiErrorModel getFailure() {
    switch (this) {
      case DataSource.noContent:
        return ApiErrorModel(errorMessage: ResponseMessage.noContent);
      case DataSource.badRequest:
        return ApiErrorModel(errorMessage: ResponseMessage.badRequest);
      case DataSource.forbidden:
        return ApiErrorModel(errorMessage: ResponseMessage.forbidden);
      case DataSource.unauthorized:
        return ApiErrorModel(errorMessage: ResponseMessage.unauthorized);
      case DataSource.notFound:
        return ApiErrorModel(errorMessage: ResponseMessage.notFound);
      case DataSource.internalServerError:
        return ApiErrorModel(errorMessage: ResponseMessage.internalServerError);
      case DataSource.connectTimeout:
        return ApiErrorModel(errorMessage: ResponseMessage.connectTimeout);
      case DataSource.cancel:
        return ApiErrorModel(errorMessage: ResponseMessage.cancel);
      case DataSource.receiveTimeout:
        return ApiErrorModel(errorMessage: ResponseMessage.receiveTimeout);
      case DataSource.sendTimeout:
        return ApiErrorModel(errorMessage: ResponseMessage.sendTimeout);
      case DataSource.cacheError:
        return ApiErrorModel(errorMessage: ResponseMessage.cacheError);
      case DataSource.noInternetConnection:
        return ApiErrorModel(
          errorMessage: ResponseMessage.noInternetConnection,
        );
      case DataSource.general:
        return ApiErrorModel(errorMessage: ResponseMessage.general);
    }
  }
}

class ApiErrorHandler implements Exception {
  late ApiErrorModel apiErrorModel;

  ApiErrorHandler.handle(dynamic error) {
    if (error is DioException) {
      // dio error so its an error from response of the API or from dio itself
      apiErrorModel = _handleError(error);
    } else {
      // default error
      apiErrorModel = DataSource.general.getFailure();
    }
  }
}

ApiErrorModel _handleError(DioException error) {
  switch (error.type) {
    case DioExceptionType.connectionTimeout:
      return DataSource.connectTimeout.getFailure();
    case DioExceptionType.sendTimeout:
      return DataSource.sendTimeout.getFailure();
    case DioExceptionType.receiveTimeout:
      return DataSource.receiveTimeout.getFailure();
    case DioExceptionType.badResponse:
      if (error.response != null &&
          error.response?.statusCode != null &&
          error.response?.statusMessage != null) {
        return ApiErrorModel.fromJson(
          _normalizeApiErrorBody(error.response?.data),
        );
      } else {
        return DataSource.general.getFailure();
      }
    case DioExceptionType.unknown:
      if (error.response != null &&
          error.response?.statusCode != null &&
          error.response?.statusMessage != null) {
        return ApiErrorModel.fromJson(
          _normalizeApiErrorBody(error.response?.data),
        );
      } else {
        return DataSource.general.getFailure();
      }
    case DioExceptionType.cancel:
      return DataSource.cancel.getFailure();
    case DioExceptionType.connectionError:
      return DataSource.noInternetConnection.getFailure();
    case DioExceptionType.badCertificate:
      return DataSource.general.getFailure();
    // Covers DioExceptionType.transformTimeout and any future enum values,
    // keeping the switch exhaustive for release (dart2js/AOT) compilation.
    default:
      return DataSource.general.getFailure();
  }
}

/// The API returns legacy errors as a string and coded domain errors as
/// `{code, message, details}`. Normalize both shapes before json_serializable
/// sees them so an error response can never throw while handling another error.
Map<String, dynamic> _normalizeApiErrorBody(dynamic data) {
  if (data is! Map) return const <String, dynamic>{};
  final body = Map<String, dynamic>.from(data);
  final rawError = body['error'];
  if (rawError is Map) {
    final details = rawError['details'];
    final detailMessages = details is List
        ? details
              .whereType<Map>()
              .map((detail) => detail['message']?.toString().trim())
              .whereType<String>()
              .where((message) => message.isNotEmpty)
              .toList()
        : const <String>[];
    // Validation responses carry a generic summary plus precise field-level
    // details. Surface those details so checkout/product forms explain exactly
    // what needs attention instead of saying only “invalid or missing data”.
    body['error'] = detailMessages.isNotEmpty
        ? detailMessages.join('\n')
        : rawError['message']?.toString();
  } else if (rawError != null && rawError is! String) {
    body['error'] = rawError.toString();
  } else if (rawError == null) {
    final message = body['message']?.toString().trim();
    if (message?.isNotEmpty == true) body['error'] = message;
  }
  return body;
}

class ApiInternalStatus {
  static const int success = 0;
  static const int failure = 1;
}
