import 'package:dio/dio.dart';
import 'api_error_model.dart';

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
        )..statusCode = error.response?.statusCode;
      } else {
        return DataSource.general.getFailure();
      }
    case DioExceptionType.unknown:
      if (error.response != null &&
          error.response?.statusCode != null &&
          error.response?.statusMessage != null) {
        return ApiErrorModel.fromJson(
          _normalizeApiErrorBody(error.response?.data),
        )..statusCode = error.response?.statusCode;
      } else {
        return DataSource.general.getFailure();
      }
    case DioExceptionType.cancel:
      return DataSource.cancel.getFailure();
    case DioExceptionType.connectionError:
      return DataSource.noInternetConnection.getFailure();
    case DioExceptionType.badCertificate:
      return DataSource.general.getFailure();
    // Covers DioExceptionType.transformTimeout and any future enum values.
    // Without this the release web build (dart2js) fails to compile on a
    // non-exhaustive switch.
    default:
      return DataSource.general.getFailure();
  }
}

/// Supports the API's `{error: String}` and `{error: {code, message}}` shapes,
/// while retaining endpoints that already return a top-level `message`.
Map<String, dynamic> _normalizeApiErrorBody(dynamic data) {
  if (data is! Map) return const <String, dynamic>{};
  final body = Map<String, dynamic>.from(data);
  if (body['message'] == null) {
    final rawError = body['error'];
    if (rawError is Map && rawError['details'] is List) {
      final details = (rawError['details'] as List)
          .whereType<Map>()
          .map((detail) => _formatValidationDetail(detail))
          .where((line) => line.isNotEmpty)
          .toList();
      body['message'] = details.isEmpty
          ? rawError['message']?.toString()
          : 'Please fix the following fields:\n${details.map((line) => '• $line').join('\n')}';
    } else {
      body['message'] = rawError is Map
          ? rawError['message']?.toString()
          : rawError?.toString();
    }
  }
  return body;
}

String _formatValidationDetail(Map<dynamic, dynamic> detail) {
  final rawField = detail['field']?.toString() ?? '';
  final message = detail['message']?.toString().trim() ?? '';
  if (message.isEmpty) return '';
  final label = _friendlyFieldLabel(rawField);
  return label.isEmpty ? message : '$label: $message';
}

String _friendlyFieldLabel(String path) {
  if (path.isEmpty || path == 'request_body') return 'Request';
  const exact = <String, String>{
    'name.en.name': 'Product name (English)',
    'name.ar.name': 'Product name (Arabic)',
    'description.en.name': 'Description (English)',
    'description.ar.name': 'Description (Arabic)',
    'originalPrice': 'Price',
    'brandId': 'Store',
    'categoryId': 'Category',
    'images': 'Product images',
    'deliveryTime': 'Delivery time',
    'deliveryNotes': 'Delivery notes',
    'minOrderQty': 'Minimum order quantity',
    'maxOrderQty': 'Maximum order quantity',
    'measurementFields': 'Measurement fields',
    'sizeGuideUrl': 'Size guide',
    'productId': 'Product',
    'variantIndex': 'Variant position',
  };
  final exactLabel = exact[path];
  if (exactLabel != null) return exactLabel;

  final parts = path.split('.');
  final friendly = parts
      .map((part) {
        final index = int.tryParse(part);
        if (index != null) return '#${index + 1}';
        return switch (part) {
          'variants' => 'Variant',
          'imagePaths' => 'images',
          'colorHex' => 'color code',
          'size' => 'size or volume',
          'color' => 'color',
          _ => part.replaceAllMapped(
            RegExp(r'([a-z])([A-Z])'),
            (match) => '${match.group(1)} ${match.group(2)!.toLowerCase()}',
          ),
        };
      })
      .join(' ');
  return friendly.isEmpty
      ? friendly
      : '${friendly[0].toUpperCase()}${friendly.substring(1)}';
}

class ApiInternalStatus {
  static const int success = 0;
  static const int failure = 1;
}
