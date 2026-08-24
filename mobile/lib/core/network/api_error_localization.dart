import 'api_error_handler.dart';

const _internalApiErrorMessages = {
  ApiErrors.badRequestError,
  ApiErrors.noContent,
  ApiErrors.forbiddenError,
  ApiErrors.unauthorizedError,
  ApiErrors.notFoundError,
  ApiErrors.conflictError,
  ApiErrors.internalServerError,
  ApiErrors.unknownError,
  ApiErrors.timeoutError,
  ApiErrors.defaultError,
  ApiErrors.cacheError,
  ApiErrors.noInternetError,
};

/// Returns a locale key for internal transport errors while preserving useful
/// server-provided messages verbatim.
String apiErrorMessageOr(String? message, String fallbackLocaleKey) {
  if (message == null || _internalApiErrorMessages.contains(message)) {
    return fallbackLocaleKey;
  }
  return message;
}
