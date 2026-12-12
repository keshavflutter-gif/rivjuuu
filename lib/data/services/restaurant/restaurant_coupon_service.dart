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

  /// Executes GET /coupon with authToken
  Future<CouponListResponse> getCoupons({
    required String authToken,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.get(
        ApiEndpoints.couponList,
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
}

