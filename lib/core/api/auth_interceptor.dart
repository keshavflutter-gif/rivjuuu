import 'package:dio/dio.dart';
import '../routes/app_router.dart';
import '../storage/token_storage_service.dart';

/// Centralized Dio interceptor responsible for:
/// 1. Injecting and sanitizing Authorization headers (preventing duplicate 'Bearer ' prefixes).
/// 2. Detecting 401 Unauthorized / Token Expired responses.
/// 3. Clearing invalid auth state and redirecting to the login flow.
/// 4. Ensuring non-auth network errors do NOT trigger unexpected logouts.
class AuthInterceptor extends Interceptor {
  final TokenStorageService Function()? tokenStorageProvider;
  final void Function()? onUnauthorized;

  AuthInterceptor({
    this.tokenStorageProvider,
    this.onUnauthorized,
  });

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // 1. Check if Authorization header was already passed in request options
    final existingAuth =
        options.headers['Authorization'] ?? options.headers['authorization'];

    if (existingAuth is String && existingAuth.trim().isNotEmpty) {
      final cleanToken = sanitizeToken(existingAuth);
      options.headers['Authorization'] = 'Bearer $cleanToken';
      options.headers['authToken'] = cleanToken;
      return handler.next(options);
    }

    // 2. If not provided and endpoint is not a public auth endpoint, retrieve latest token
    final isPublicEndpoint = options.path.contains('/auth/login') ||
        options.path.contains('/auth/register');

    if (!isPublicEndpoint) {
      try {
        final storage = tokenStorageProvider != null
            ? tokenStorageProvider!()
            : await TokenStorageService.getInstance();
        final token = await storage.getAccessToken();

        if (token != null && token.trim().isNotEmpty) {
          final cleanToken = sanitizeToken(token);
          options.headers['Authorization'] = 'Bearer $cleanToken';
          options.headers['authToken'] = cleanToken;
        }
      } catch (_) {}
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final statusCode = err.response?.statusCode;
    final responseData = err.response?.data;

    bool isUnauthorized = statusCode == 401;
    if (!isUnauthorized && responseData is Map) {
      final errorMsg =
          (responseData['error'] ?? responseData['message'] ?? '')
              .toString()
              .toLowerCase();
      if (errorMsg.contains('unauthorized') ||
          errorMsg.contains('token expired')) {
        isUnauthorized = true;
      }
    }

    if (isUnauthorized) {
      // 1. Clear expired authentication tokens from storage
      try {
        final storage = tokenStorageProvider != null
            ? tokenStorageProvider!()
            : await TokenStorageService.getInstance();
        await storage.clearSession();
      } catch (_) {}

      // 2. Redirect to login flow
      if (onUnauthorized != null) {
        onUnauthorized!();
      } else {
        AppRoutes.navigatorKey.currentState?.pushNamedAndRemoveUntil(
          AppRoutes.login,
          (route) => false,
        );
      }
    }

    return handler.next(err);
  }

  /// Strips any leading 'Bearer ' (case-insensitive) to prevent duplicate prefixes.
  static String sanitizeToken(String rawToken) {
    var token = rawToken.trim();
    while (token.toLowerCase().startsWith('bearer ')) {
      token = token.substring(7).trim();
    }
    return token;
  }
}
