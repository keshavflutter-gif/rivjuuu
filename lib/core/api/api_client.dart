import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'api_endpoints.dart';
import 'auth_interceptor.dart';

class ApiClient {
  static ApiClient? _instance;
  late final Dio _dio;

  ApiClient._internal({Dio? customDio, AuthInterceptor? customAuthInterceptor}) {
    _dio = customDio ??
        Dio(
          BaseOptions(
            baseUrl: ApiEndpoints.baseUrl,
            connectTimeout: ApiEndpoints.connectTimeout,
            receiveTimeout: ApiEndpoints.receiveTimeout,
            sendTimeout: ApiEndpoints.sendTimeout,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
            responseType: ResponseType.json,
          ),
        );

    _dio.interceptors.add(customAuthInterceptor ?? AuthInterceptor());
    _dio.interceptors.add(_createLoggingInterceptor());
  }

  factory ApiClient({Dio? customDio, AuthInterceptor? customAuthInterceptor}) {
    if (customDio != null || customAuthInterceptor != null) {
      return ApiClient._internal(
        customDio: customDio,
        customAuthInterceptor: customAuthInterceptor,
      );
    }
    _instance ??= ApiClient._internal();
    return _instance!;
  }

  Dio get dio => _dio;

  Interceptor _createLoggingInterceptor() {
    return InterceptorsWrapper(
      onRequest: (options, handler) {
        if (kDebugMode) {
          final apiName = _resolveApiName(options);
          final buffer = StringBuffer();
          buffer.writeln('======================================================================');
          buffer.writeln('--> [API REQUEST] 🚀 [$apiName] ${options.method} ${options.uri}');
          if (options.headers.isNotEmpty) {
            buffer.writeln('Headers: ${options.headers}');
          }
          if (options.data != null) {
            buffer.writeln('Request Body:\n${_formatJson(options.data)}');
          }
          buffer.writeln('======================================================================');
          debugPrint(buffer.toString());
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        if (kDebugMode) {
          final apiName = _resolveApiName(response.requestOptions);
          final buffer = StringBuffer();
          buffer.writeln('======================================================================');
          buffer.writeln('<-- [API RESPONSE - ${response.statusCode}] 📥 [$apiName] ${response.requestOptions.method} ${response.requestOptions.uri}');
          buffer.writeln('Response Body:\n${_formatJson(response.data)}');
          buffer.writeln('======================================================================');
          debugPrint(buffer.toString());
        }
        return handler.next(response);
      },
      onError: (DioException error, handler) {
        if (kDebugMode) {
          final apiName = _resolveApiName(error.requestOptions);
          final buffer = StringBuffer();
          buffer.writeln('======================================================================');
          buffer.writeln('<-- [API ERROR - ${error.response?.statusCode ?? "NO_STATUS"}] ❌ [$apiName] ${error.requestOptions.method} ${error.requestOptions.uri}');
          buffer.writeln('Error Type: ${error.type}');
          buffer.writeln('Error Message: ${error.message}');
          if (error.response?.data != null) {
            buffer.writeln('Error Response Body:\n${_formatJson(error.response?.data)}');
          }
          buffer.writeln('======================================================================');
          debugPrint(buffer.toString());
        }
        return handler.next(error);
      },
    );
  }

  /// Resolves a readable API name from request options / method + path
  String _resolveApiName(RequestOptions options) {
    final explicit = options.extra['apiName']?.toString().trim();
    if (explicit != null && explicit.isNotEmpty) {
      return explicit;
    }

    final method = options.method.toUpperCase();
    final path = options.uri.path;

    if (path == ApiEndpoints.login) return 'Login';
    if (path == ApiEndpoints.logout) return 'Logout';
    if (path == ApiEndpoints.registerCustomer) return 'Register Customer';
    if (path == ApiEndpoints.registerRestaurant) return 'Register Restaurant';
    if (path == ApiEndpoints.restaurantCategory) {
      return 'Restaurant Category List';
    }
    if (path == ApiEndpoints.customerProfile) {
      return method == 'GET' ? 'Get Customer Profile' : 'Update Customer Profile';
    }
    if (path == ApiEndpoints.customerSettings) {
      return method == 'GET'
          ? 'Get Customer Settings'
          : 'Update Customer Settings';
    }
    if (path == ApiEndpoints.restaurantSettings) {
      return method == 'GET'
          ? 'Get Restaurant Settings'
          : 'Update Restaurant Settings';
    }
    if (path == ApiEndpoints.restaurantProfile) {
      return method == 'GET'
          ? 'Get Restaurant Profile'
          : 'Update Restaurant Profile';
    }
    if (path.startsWith('/restaurant/images/') && method == 'DELETE') {
      return 'Delete Restaurant Gallery Image';
    }
    if (RegExp(r'^/restaurant/[^/]+$').hasMatch(path)) {
      return method == 'GET'
          ? 'Get Restaurant Detail'
          : 'Update Restaurant Profile';
    }

    if (path == ApiEndpoints.menuSections) {
      return method == 'GET' ? 'Menu Category List' : 'Create Menu Category';
    }
    if (RegExp(r'^/menu/sections/[^/]+/delete$').hasMatch(path)) {
      return 'Delete Menu Category';
    }
    if (RegExp(r'^/menu/sections/[^/]+$').hasMatch(path)) {
      return method == 'GET' ? 'Get Menu Category' : 'Update Menu Category';
    }

    if (path == ApiEndpoints.menuItems) {
      return method == 'GET' ? 'Menu Item List' : 'Create Menu Item';
    }
    if (RegExp(r'^/menu/items/[^/]+/delete$').hasMatch(path)) {
      return 'Delete Menu Item';
    }
    if (RegExp(r'^/menu/items/[^/]+/sold-out$').hasMatch(path)) {
      return 'Update Menu Item Soldout';
    }
    if (RegExp(r'^/menu/items/[^/]+$').hasMatch(path)) {
      return 'Update Menu Item';
    }

    if (path == ApiEndpoints.menuAssets) {
      return method == 'GET'
          ? 'Menu Photo & PDF List'
          : 'Create Add Menu Photo & PDF';
    }
    if (RegExp(r'^/menu/assets/[^/]+/delete$').hasMatch(path)) {
      return 'Delete Menu Photo & PDF';
    }
    if (RegExp(r'^/menu/assets/[^/]+$').hasMatch(path)) {
      return 'Update Menu Photo & PDF';
    }

    if (path == ApiEndpoints.staticPages) {
      return 'Static Page List';
    }
    if (RegExp(r'^/staticpage/[^/]+$').hasMatch(path)) {
      return 'Static Page Detail';
    }

    if (path == ApiEndpoints.couponList) {
      return 'Coupon List';
    }
    if (path == ApiEndpoints.couponCreate) {
      return 'Coupon Create';
    }
    if (RegExp(r'^/coupon/[^/]+/status$').hasMatch(path)) {
      return 'Activate / Deactivate Coupon Status';
    }
    if (RegExp(r'^/coupon/[^/]+/reuse$').hasMatch(path)) {
      return 'Reuse Expired / Inactive Coupon';
    }
    if (RegExp(r'^/coupon/[^/]+/delete$').hasMatch(path)) {
      return 'Delete Coupon';
    }
    if (RegExp(r'^/coupon/[^/]+$').hasMatch(path)) {
      return method == 'GET' ? 'Coupon Detail' : 'Update Coupon';
    }

    return '$method $path';
  }

  /// Formats JSON for clean, multiline console output
  String _formatJson(dynamic data) {
    try {
      if (data is Map || data is List) {
        return const JsonEncoder.withIndent('  ').convert(data);
      }
      if (data is String) {
        final decoded = jsonDecode(data);
        return const JsonEncoder.withIndent('  ').convert(decoded);
      }
      return data.toString();
    } catch (_) {
      return data.toString();
    }
  }
}
