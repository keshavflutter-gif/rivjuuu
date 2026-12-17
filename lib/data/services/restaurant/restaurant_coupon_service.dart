import 'package:dio/dio.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exception.dart';
import '../../models/restaurant/restaurant_coupon_api_model.dart';

class RestaurantCouponService {
  final ApiClient _apiClient;

  RestaurantCouponService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  String _cleanToken(String authToken) => authToken
      .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
      .trim();

  /// Executes POST /coupon/create with authToken
  Future<CreateCouponResponse> createCoupon({
    required String authToken,
    required CreateCouponRequest request,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.post(
        ApiEndpoints.couponCreate,
        data: request.toJson(),
        options: Options(
          headers: {
            if (token.isNotEmpty) ...{
              'Authorization': 'Bearer $token',
              'authToken': token,
            },
          },
        ),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = CreateCouponResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to create coupon.',
        );
      }
      throw const ApiException(
        message: 'Invalid coupon response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Unexpected error: $e');
    }
  }

  /// Executes `GET /coupon?tab=<tab>&locale=<locale>` with authToken
  Future<CouponListResponse> getCoupons({
    required String authToken,
    String tab = 'active',
    String locale = 'en',
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.get(
        ApiEndpoints.couponList,
        queryParameters: {
          'tab': tab,
          'locale': locale,
        },
        options: Options(
          headers: {
            if (token.isNotEmpty) ...{
              'Authorization': 'Bearer $token',
              'authToken': token,
            },
          },
        ),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = CouponListResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to retrieve coupons.',
        );
      }
      throw const ApiException(
        message: 'Invalid coupon list response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Unexpected error: $e');
    }
  }

  /// Executes POST /coupon/{id} with authToken
  Future<CreateCouponResponse> updateCoupon({
    required String authToken,
    required String couponId,
    required UpdateCouponRequest request,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.post(
        '${ApiEndpoints.couponList}/$couponId',
        data: request.toJson(),
        options: Options(
          headers: {
            if (token.isNotEmpty) ...{
              'Authorization': 'Bearer $token',
              'authToken': token,
            },
          },
        ),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = CreateCouponResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to update coupon.',
        );
      }
      throw const ApiException(
        message: 'Invalid update coupon response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Unexpected error: $e');
    }
  }

  /// Executes `GET /coupon/{id}?locale=<locale>` with authToken
  Future<CouponDetailResponse> getCouponDetails({
    required String authToken,
    required String couponId,
    String locale = 'en',
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.get(
        '${ApiEndpoints.couponList}/$couponId',
        queryParameters: {'locale': locale},
        options: Options(
          headers: {
            if (token.isNotEmpty) ...{
              'Authorization': 'Bearer $token',
              'authToken': token,
            },
          },
        ),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = CouponDetailResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to retrieve coupon details.',
        );
      }
      throw const ApiException(
        message: 'Invalid coupon details response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Unexpected error: $e');
    }
  }

  /// Executes `POST /coupon/{id}/status` with authToken
  Future<CreateCouponResponse> toggleCouponStatus({
    required String authToken,
    required String couponId,
    required bool isActive,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.post(
        '${ApiEndpoints.couponList}/$couponId/status',
        data: {'isActive': isActive},
        options: Options(
          headers: {
            if (token.isNotEmpty) ...{
              'Authorization': 'Bearer $token',
              'authToken': token,
            },
          },
        ),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = CreateCouponResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to update coupon status.',
        );
      }
      throw const ApiException(
        message: 'Invalid coupon status response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Unexpected error: $e');
    }
  }

  /// Executes `POST /coupon/{id}/reuse` with authToken
  Future<CreateCouponResponse> reuseCoupon({
    required String authToken,
    required String couponId,
    required String validFrom,
    required String validUntil,
    bool publishAsActive = true,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.post(
        '${ApiEndpoints.couponList}/$couponId/reuse',
        data: {
          'validFrom': validFrom,
          'validUntil': validUntil,
          'publishAsActive': publishAsActive,
        },
        options: Options(
          headers: {
            if (token.isNotEmpty) ...{
              'Authorization': 'Bearer $token',
              'authToken': token,
            },
          },
        ),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = CreateCouponResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to reuse coupon.',
        );
      }
      throw const ApiException(
        message: 'Invalid reuse coupon response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Unexpected error: $e');
    }
  }

  /// Executes `POST /coupon/{id}/delete` with authToken
  Future<DeleteCouponResponse> deleteCoupon({
    required String authToken,
    required String couponId,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.post(
        '${ApiEndpoints.couponList}/$couponId/delete',
        options: Options(
          headers: {
            if (token.isNotEmpty) ...{
              'Authorization': 'Bearer $token',
              'authToken': token,
            },
          },
        ),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = DeleteCouponResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to delete coupon.',
        );
      }
      throw const ApiException(
        message: 'Invalid delete coupon response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: 'Unexpected error: $e');
    }
  }
}

