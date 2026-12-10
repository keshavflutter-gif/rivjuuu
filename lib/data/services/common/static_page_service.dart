import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exception.dart';
import '../../models/common/static_page_api_model.dart';

class StaticPageService {
  final ApiClient _apiClient;

  StaticPageService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  Map<String, dynamic> _headers(String? authToken) {
    final token = (authToken ?? '')
        .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
        .trim();
    if (token.isEmpty) return const {};
    return {
      'Authorization': 'Bearer $token',
      'authToken': token,
    };
  }

  /// Executes GET /staticpage
  Future<StaticPageListResponse> getStaticPages({String? authToken}) async {
    try {
      final response = await _apiClient.dio.get(
        ApiEndpoints.staticPages,
        options: Options(headers: _headers(authToken)),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = StaticPageListResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to load static pages.',
        );
      }
      throw const ApiException(
        message: 'Invalid static page list response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Executes GET /staticpage/{id}
  Future<StaticPageDetailResponse> getStaticPageDetail({
    required String id,
    String? authToken,
  }) async {
    try {
      final response = await _apiClient.dio.get(
        '${ApiEndpoints.staticPages}/$id',
        options: Options(headers: _headers(authToken)),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = StaticPageDetailResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to load static page details.',
        );
      }
      throw const ApiException(
        message: 'Invalid static page detail response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }
}

