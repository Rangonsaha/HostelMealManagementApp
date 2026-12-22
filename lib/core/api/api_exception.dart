import 'package:dio/dio.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:hostel_meal/core/l10n.dart';
import 'package:hostel_meal/l10n/app_localizations.dart';

/// One error type for every failed API call, built from RFC 7807 problem+json.
class ApiException implements Exception {
  ApiException({
    required this.kind,
    this.statusCode,
    this.title,
    this.detail,
    Map<String, List<String>>? fieldErrors,
    this.code,
    this.retryAfterSeconds,
  }) : fieldErrors = fieldErrors ?? const {};

  final ApiErrorKind kind;
  final int? statusCode;
  final String? title;
  final String? detail;

  /// Machine-readable problem+json `code` extension (e.g. `email_not_verified`).
  final String? code;

  /// Seconds from the `Retry-After` header, when the server sent one.
  final int? retryAfterSeconds;

  /// Validation messages keyed by lower-cased field name (the API sends `Name`, `Email`…).
  final Map<String, List<String>> fieldErrors;

  /// Messages for one form field, matched case-insensitively.
  List<String> errorsFor(String field) => fieldErrors[field.toLowerCase()] ?? const [];

  /// A short message that is safe and useful to show the user.
  /// The server's message, unless it is only a generic HTTP reason phrase.
  String? get _specific {
    const generic = {
      'bad request',
      'unauthorized',
      'forbidden',
      'not found',
      'conflict',
      'too many requests',
      'service unavailable',
      'internal server error',
      'one or more validation errors occurred.',
    };
    for (final m in [detail, title]) {
      if (m != null && m.trim().isNotEmpty && !generic.contains(m.trim().toLowerCase())) return m;
    }
    return null;
  }

  /// The resend cooldown is 60 seconds; a longer wait means the per-day send cap was reached.
  static const int resendCooldownSeconds = 60;

  /// True when a resend was refused because the per-day email cap was reached (not the 60 s cooldown).
  bool get isDailySendCap => code == 'verification_resend_too_soon' && (retryAfterSeconds ?? 0) > resendCooldownSeconds;

  /// A translated message for the server's stable error codes, so they follow the app language.
  String? _forCode(AppLocalizations l) {
    switch (code) {
      case 'email_not_verified':
        return l.errEmailNotVerified;
      case 'verification_code_invalid':
        return l.errVerificationCodeInvalid;
      case 'verification_code_expired':
        return l.errVerificationCodeExpired;
      case 'verification_resend_too_soon':
        return isDailySendCap ? l.errVerificationDailyLimit : l.errVerificationResendTooSoon;
      case 'email_already_verified':
        return l.errEmailAlreadyVerified;
      case 'email_send_failed':
        return l.errEmailSendFailed;
      case 'email_verification_unavailable':
        return l.errEmailVerificationUnavailable;
      case 'reset_code_invalid':
        return l.errResetCodeInvalid;
      case 'password_reset_unavailable':
        return l.errPasswordResetUnavailable;
    }
    return null;
  }

  String get userMessage {
    final l = currentL10n();
    final translated = _forCode(l);
    if (translated != null) return translated;
    switch (kind) {
      case ApiErrorKind.validation:
        if (fieldErrors.isNotEmpty) return fieldErrors.values.expand((e) => e).first;
        return _specific ?? l.errValidation;
      case ApiErrorKind.unauthorized:
        return _specific ?? l.errUnauthorized;
      case ApiErrorKind.forbidden:
        return _specific ?? l.errForbidden;
      case ApiErrorKind.notFound:
        return _specific ?? l.errNotFound;
      case ApiErrorKind.conflict:
        return _specific ?? l.errConflict;
      case ApiErrorKind.rateLimited:
        return l.errRateLimited;
      case ApiErrorKind.unavailable:
        return _specific ?? l.errUnavailable;
      case ApiErrorKind.server:
        return l.errServer;
      case ApiErrorKind.network:
        return l.errNetwork;
      case ApiErrorKind.unknown:
        return _specific ?? l.genericError;
    }
  }

  static ApiErrorKind kindForStatus(int? status) {
    switch (status) {
      case 400:
        return ApiErrorKind.validation;
      case 401:
        return ApiErrorKind.unauthorized;
      case 403:
        return ApiErrorKind.forbidden;
      case 404:
        return ApiErrorKind.notFound;
      case 409:
        return ApiErrorKind.conflict;
      case 429:
        return ApiErrorKind.rateLimited;
      case 503:
        return ApiErrorKind.unavailable;
    }
    if (status != null && status >= 500) return ApiErrorKind.server;
    return ApiErrorKind.unknown;
  }

  /// Builds an [ApiException] from a status code and a (possibly problem+json) body.
  factory ApiException.fromResponse(int? status, Object? body, {int? retryAfterSeconds}) {
    String? title;
    String? code;
    String? detail;
    final fields = <String, List<String>>{};
    if (body is Map) {
      title = body['title']?.toString();
      detail = body['detail']?.toString();
      code = body['code']?.toString();
      final errors = body['errors'];
      if (errors is Map) {
        errors.forEach((key, value) {
          final messages = value is List ? value.map((e) => e.toString()).toList() : [value.toString()];
          fields[key.toString().toLowerCase()] = messages;
        });
      }
    }
    return ApiException(
      kind: kindForStatus(status),
      statusCode: status,
      title: title,
      detail: detail,
      fieldErrors: fields,
      code: code,
      retryAfterSeconds: retryAfterSeconds,
    );
  }

  factory ApiException.fromDio(DioException e) {
    final response = e.response;
    if (response != null) {
      return ApiException.fromResponse(
        response.statusCode,
        response.data,
        retryAfterSeconds: int.tryParse(response.headers.value('retry-after')?.trim() ?? ''),
      );
    }
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return ApiException(kind: ApiErrorKind.network);
      default:
        return ApiException(kind: ApiErrorKind.unknown);
    }
  }

  @override
  String toString() => 'ApiException($kind, $statusCode, $title)';
}
