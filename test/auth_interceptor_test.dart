import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivjuuu/core/api/auth_interceptor.dart';
import 'package:rivjuuu/core/storage/token_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestErrorHandler extends ErrorInterceptorHandler {
  DioException? errorPassed;

  @override
  void next(DioException err) {
    errorPassed = err;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('TokenStorageService Token Expiry & Sanitization Tests', () {
    setUp(() {
      TokenStorageService.resetForTesting();
      SharedPreferences.setMockInitialValues({});
    });

    test('sanitizeToken removes duplicate or case-insensitive Bearer prefixes', () {
      expect(AuthInterceptor.sanitizeToken('Bearer my_token'), 'my_token');
      expect(AuthInterceptor.sanitizeToken('bearer my_token'), 'my_token');
      expect(AuthInterceptor.sanitizeToken('Bearer Bearer my_token'), 'my_token');
      expect(AuthInterceptor.sanitizeToken('my_token'), 'my_token');
    });

    test('isTokenExpired returns false for non-JWT mock tokens in testing', () {
      expect(TokenStorageService.isTokenExpired('mock_token'), false);
      expect(TokenStorageService.isTokenExpired('test_access_token'), false);
    });

    test('isTokenExpired correctly detects expired and valid JWT tokens', () {
      // Create an expired JWT token (exp in past: 1000 seconds ago)
      final pastExp = (DateTime.now().millisecondsSinceEpoch ~/ 1000) - 1000;
      final expiredPayload = base64Url
          .encode(utf8.encode(jsonEncode({'userId': 'u1', 'exp': pastExp})))
          .replaceAll('=', '');
      final expiredJwt = 'eyJhbGciOiJIUzI1NiJ9.$expiredPayload.signature';

      expect(TokenStorageService.isTokenExpired(expiredJwt), true);

      // Create a valid JWT token (exp in future: 7200 seconds in future)
      final futureExp = (DateTime.now().millisecondsSinceEpoch ~/ 1000) + 7200;
      final validPayload = base64Url
          .encode(utf8.encode(jsonEncode({'userId': 'u2', 'exp': futureExp})))
          .replaceAll('=', '');
      final validJwt = 'eyJhbGciOiJIUzI1NiJ9.$validPayload.signature';

      expect(TokenStorageService.isTokenExpired(validJwt), false);
    });

    test('getAccessToken and isLoggedIn clean up and return null/false when token is expired', () async {
      final pastExp = (DateTime.now().millisecondsSinceEpoch ~/ 1000) - 3600;
      final expiredPayload = base64Url
          .encode(utf8.encode(jsonEncode({'userId': 'u1', 'exp': pastExp})))
          .replaceAll('=', '');
      final expiredJwt = 'eyJhbGciOiJIUzI1NiJ9.$expiredPayload.signature';

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_access_token', expiredJwt);
      await prefs.setString('auth_refresh_token', 'refresh_jwt');
      final storage = await TokenStorageService.getInstance(prefs: prefs);

      // Checking isLoggedIn should detect expired token, clear it and return false
      final loggedIn = await storage.isLoggedIn();
      expect(loggedIn, false);

      final tokenAfter = await storage.getAccessToken();
      expect(tokenAfter, isNull);
    });
  });

  group('AuthInterceptor Tests', () {
    setUp(() {
      TokenStorageService.resetForTesting();
      SharedPreferences.setMockInitialValues({});
    });

    test('onRequest sanitizes existing Authorization header and adds authToken', () async {
      final interceptor = AuthInterceptor();
      final options = RequestOptions(
        path: '/customer/profile',
        headers: {
          'Authorization': 'Bearer Bearer raw_token_123',
        },
      );

      final handler = RequestInterceptorHandler();
      interceptor.onRequest(options, handler);

      expect(options.headers['Authorization'], 'Bearer raw_token_123');
      expect(options.headers['authToken'], 'raw_token_123');
    });

    test('onRequest automatically injects stored token if missing on protected endpoints', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_access_token', 'stored_jwt_token');
      final storage = await TokenStorageService.getInstance(prefs: prefs);

      final interceptor = AuthInterceptor(tokenStorageProvider: () => storage);
      final options = RequestOptions(
        path: '/customer/profile',
        headers: {},
      );

      final handler = RequestInterceptorHandler();
      interceptor.onRequest(options, handler);

      // Yield microtask to allow async token lookup
      await Future<void>.delayed(Duration.zero);

      expect(options.headers['Authorization'], 'Bearer stored_jwt_token');
      expect(options.headers['authToken'], 'stored_jwt_token');
    });

    test('onError on 401 Unauthorized clears session and calls onUnauthorized callback', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_access_token', 'expired_token');
      final storage = await TokenStorageService.getInstance(prefs: prefs);

      bool unauthorizedCalled = false;
      final interceptor = AuthInterceptor(
        tokenStorageProvider: () => storage,
        onUnauthorized: () {
          unauthorizedCalled = true;
        },
      );

      final options = RequestOptions(path: '/customer/profile');
      final dioException = DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 401,
          data: {
            'success': 0,
            'error': 'Unauthorized: Token expired',
          },
        ),
        type: DioExceptionType.badResponse,
      );

      final handler = TestErrorHandler();
      interceptor.onError(dioException, handler);
      await Future<void>.delayed(Duration.zero);

      expect(unauthorizedCalled, true);
      // Session should be cleared from storage
      expect(await storage.getAccessToken(), isNull);
    });

    test('onError on 500 or network error does NOT clear session or trigger logout', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_access_token', 'valid_token');
      final storage = await TokenStorageService.getInstance(prefs: prefs);

      bool unauthorizedCalled = false;
      final interceptor = AuthInterceptor(
        tokenStorageProvider: () => storage,
        onUnauthorized: () {
          unauthorizedCalled = true;
        },
      );

      final options = RequestOptions(path: '/customer/profile');
      final dioException = DioException(
        requestOptions: options,
        response: Response(
          requestOptions: options,
          statusCode: 500,
          data: {'error': 'Internal Server Error'},
        ),
        type: DioExceptionType.badResponse,
      );

      final handler = TestErrorHandler();
      interceptor.onError(dioException, handler);
      await Future<void>.delayed(Duration.zero);

      expect(unauthorizedCalled, false);
      // Session must remain intact
      expect(await storage.getAccessToken(), 'valid_token');
    });
  });
}
