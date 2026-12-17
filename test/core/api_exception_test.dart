import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hostel_meal/core/api/api_exception.dart';
import 'package:hostel_meal/core/enums.dart';
import 'package:intl/intl.dart';

void main() {
  emailVerificationTests();
  test('validation problem+json maps field errors case-insensitively', () {
    final e = ApiException.fromResponse(400, {
      'title': 'One or more validation errors occurred.',
      'status': 400,
      'errors': {
        'Email': ['The Email field is not a valid e-mail address.'],
        'Password': ['Too short'],
      },
    });
    expect(e.kind, ApiErrorKind.validation);
    expect(e.errorsFor('email'), ['The Email field is not a valid e-mail address.']);
    expect(e.errorsFor('PASSWORD'), ['Too short']);
    expect(e.userMessage, 'The Email field is not a valid e-mail address.');
  });

  test('401 login failure uses the server title', () {
    final e = ApiException.fromResponse(401, {'title': 'Invalid login or password.', 'status': 401});
    expect(e.kind, ApiErrorKind.unauthorized);
    expect(e.userMessage, 'Invalid login or password.');
  });

  test('409 shows the server detail', () {
    final e = ApiException.fromResponse(409, {'title': 'Conflict', 'detail': 'The last active admin cannot leave.'});
    expect(e.kind, ApiErrorKind.conflict);
    expect(e.userMessage, 'The last active admin cannot leave.');
  });

  test('status codes map to kinds', () {
    expect(ApiException.kindForStatus(403), ApiErrorKind.forbidden);
    expect(ApiException.kindForStatus(404), ApiErrorKind.notFound);
    expect(ApiException.kindForStatus(429), ApiErrorKind.rateLimited);
    expect(ApiException.kindForStatus(503), ApiErrorKind.unavailable);
    expect(ApiException.kindForStatus(500), ApiErrorKind.server);
  });

  test('non-JSON body does not crash', () {
    final e = ApiException.fromResponse(500, '<html>oops</html>');
    expect(e.kind, ApiErrorKind.server);
    expect(e.userMessage, isNotEmpty);
  });

  test('connection errors become network errors', () {
    final e = ApiException.fromDio(
      DioException(
        requestOptions: RequestOptions(path: '/x'),
        type: DioExceptionType.connectionError,
      ),
    );
    expect(e.kind, ApiErrorKind.network);
  });
}

void emailVerificationTests() {
  test('ApiException.fromResponse reads the code extension', () {
    final e = ApiException.fromResponse(403, {'title': 'x', 'code': 'email_not_verified'});
    expect(e.code, 'email_not_verified');
    expect(ApiException.fromResponse(403, {'title': 'x'}).code, isNull);
  });

  test('ApiException.fromDio reads the Retry-After header', () {
    final req = RequestOptions(path: '/x');
    final e = ApiException.fromDio(
      DioException(
        requestOptions: req,
        response: Response(
          requestOptions: req,
          statusCode: 429,
          headers: Headers.fromMap({
            'retry-after': ['42'],
          }),
          data: {'title': 'Too Many Requests', 'code': 'verification_resend_too_soon'},
        ),
      ),
    );
    expect(e.retryAfterSeconds, 42);
    expect(e.code, 'verification_resend_too_soon');
    expect(e.kind, ApiErrorKind.rateLimited);
    expect(ApiException.fromResponse(429, null).retryAfterSeconds, isNull);
  });

  test('verification error codes are translated instead of showing the server English text', () {
    ApiException e(int status, String code, {int? retry}) =>
        ApiException.fromResponse(status, {'title': 'Server English.', 'code': code}, retryAfterSeconds: retry);
    expect(e(403, 'email_not_verified').userMessage, 'Please verify your email address first.');
    expect(e(400, 'verification_code_invalid').userMessage, 'That code is not correct.');
    expect(e(400, 'verification_code_expired').userMessage, 'This code has expired. Tap Resend code for a new one.');
    expect(
      e(429, 'verification_resend_too_soon', retry: 30).userMessage,
      'Please wait a moment before requesting a new code.',
    );
    expect(e(429, 'verification_resend_too_soon', retry: 30).isDailySendCap, isFalse);
    expect(
      e(429, 'verification_resend_too_soon', retry: 3600).userMessage,
      "You've reached today's limit of codes. Please try again later.",
    );
    expect(e(429, 'verification_resend_too_soon', retry: 3600).isDailySendCap, isTrue);
    expect(e(409, 'email_already_verified').userMessage, 'Your email address is already verified.');
    expect(e(503, 'email_send_failed').userMessage, "We couldn't send the email. Try again in a minute.");
    expect(e(503, 'email_verification_unavailable').userMessage, "Email verification isn't available right now.");
    // Unknown codes keep the old behaviour (server text).
    expect(e(409, 'something_else').userMessage, 'Server English.');
  });

  test('verification error codes follow the app language (Bangla)', () {
    final previous = Intl.defaultLocale;
    Intl.defaultLocale = 'bn';
    addTearDown(() => Intl.defaultLocale = previous);
    final e = ApiException.fromResponse(400, {
      'title': 'That code is not correct.',
      'code': 'verification_code_invalid',
    });
    expect(e.userMessage, 'কোডটি সঠিক নয়।');
    final cap = ApiException.fromResponse(429, {
      'title': 'x',
      'code': 'verification_resend_too_soon',
    }, retryAfterSeconds: 7200);
    expect(cap.userMessage, 'আজকের কোড পাঠানোর সীমা শেষ। পরে আবার চেষ্টা করুন।');
  });

  test('password reset error codes are translated', () {
    ApiException e(int status, String code) => ApiException.fromResponse(status, {'title': 'Server English.', 'code': code});
    expect(e(400, 'reset_code_invalid').userMessage, 'That code is not correct.');
    expect(e(400, 'reset_code_expired').userMessage, 'This code has expired. Request a new one.');
    expect(
      e(503, 'password_reset_unavailable').userMessage,
      "Password reset isn't available right now. Ask your hostel admin for help.",
    );
  });

  test('password reset error codes follow the app language (Bangla)', () {
    final previous = Intl.defaultLocale;
    Intl.defaultLocale = 'bn';
    addTearDown(() => Intl.defaultLocale = previous);
    expect(ApiException.fromResponse(400, {'title': 'x', 'code': 'reset_code_expired'}).userMessage, 'কোডটির মেয়াদ শেষ। নতুন কোড চান।');
  });
}
