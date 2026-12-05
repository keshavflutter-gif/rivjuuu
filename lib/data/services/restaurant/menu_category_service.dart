import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exception.dart';
import '../../models/restaurant/menu_category_api_model.dart';

class MenuCategoryService {
  final ApiClient _apiClient;

  MenuCategoryService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  String _cleanToken(String authToken) => authToken
      .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
      .trim();

  /// Executes POST /menu/sections with authToken
  Future<CreateMenuSectionResponse> createMenuSection({
    required String authToken,
    required CreateMenuSectionRequest request,
  }) {
    return _sendMenuSection(
      authToken: authToken,
      endpoint: ApiEndpoints.menuSections,
      request: request,
      fallbackError: 'Failed to create menu category.',
    );
  }

  /// Executes POST /menu/sections/{id} with authToken
  Future<CreateMenuSectionResponse> updateMenuSection({
    required String authToken,
    required String sectionId,
    required CreateMenuSectionRequest request,
  }) {
    return _sendMenuSection(
      authToken: authToken,
      endpoint: '${ApiEndpoints.menuSections}/$sectionId',
      request: request,
      fallbackError: 'Failed to update menu category.',
    );
  }

  Future<CreateMenuSectionResponse> _sendMenuSection({
    required String authToken,
    required String endpoint,
    required CreateMenuSectionRequest request,
    required String fallbackError,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.post(
        endpoint,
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
        final parsed = CreateMenuSectionResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty ? parsed.message : fallbackError,
        );
      }
      throw const ApiException(
        message: 'Invalid menu category response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Executes GET /menu/sections with authToken
  Future<MenuSectionListResponse> getMenuSections({
    required String authToken,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.get(
        ApiEndpoints.menuSections,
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
        final parsed = MenuSectionListResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to load menu categories.',
        );
      }
      throw const ApiException(
        message: 'Invalid menu category list response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Executes POST /menu/sections/{id}/delete with authToken
  Future<DeleteMenuSectionResponse> deleteMenuSection({
    required String authToken,
    required String sectionId,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.post(
        '${ApiEndpoints.menuSections}/$sectionId/delete',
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
        final parsed = DeleteMenuSectionResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to delete menu category.',
        );
      }
      throw const ApiException(
        message: 'Invalid delete menu category response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }
}

