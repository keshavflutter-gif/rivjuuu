import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exception.dart';
import '../../models/restaurant/menu_item_api_model.dart';

class MenuItemService {
  final ApiClient _apiClient;

  MenuItemService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  String _cleanToken(String authToken) => authToken
      .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
      .trim();

  /// Executes POST /menu/items with multipart/form-data and authToken
  Future<CreateMenuItemResponse> createMenuItem({
    required String authToken,
    required CreateMenuItemRequest request,
  }) {
    return _sendMenuItemFormData(
      authToken: authToken,
      endpoint: ApiEndpoints.menuItems,
      request: request,
      fallbackError: 'Failed to create menu item.',
    );
  }

  /// Executes POST /menu/items/{id} with multipart/form-data and authToken
  Future<CreateMenuItemResponse> updateMenuItem({
    required String authToken,
    required String itemId,
    required CreateMenuItemRequest request,
  }) {
    return _sendMenuItemFormData(
      authToken: authToken,
      endpoint: '${ApiEndpoints.menuItems}/$itemId',
      request: request,
      fallbackError: 'Failed to update menu item.',
    );
  }

  Future<CreateMenuItemResponse> _sendMenuItemFormData({
    required String authToken,
    required String endpoint,
    required CreateMenuItemRequest request,
    required String fallbackError,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final formMap = <String, dynamic>{
        'itemName': request.itemName,
        'price': request.price,
        'description': request.description,
        'categoryId': request.categoryId,
      };

      final filePath = request.filePath?.trim();
      if (filePath != null && filePath.isNotEmpty) {
        final fileName = filePath.split(RegExp(r'[/\\]')).last;
        formMap['file'] = await MultipartFile.fromFile(
          filePath,
          filename: fileName.isNotEmpty ? fileName : 'menu_item.jpg',
        );
      }

      final response = await _apiClient.dio.post(
        endpoint,
        data: FormData.fromMap(formMap),
        options: Options(
          contentType: 'multipart/form-data',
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
        final parsed = CreateMenuItemResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty ? parsed.message : fallbackError,
        );
      }
      throw const ApiException(
        message: 'Invalid menu item response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Executes GET /menu/items with authToken
  Future<MenuItemListResponse> getMenuItems({
    required String authToken,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.get(
        ApiEndpoints.menuItems,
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
        final parsed = MenuItemListResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to load menu items.',
        );
      }
      throw const ApiException(
        message: 'Invalid menu item list response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Executes POST /menu/items/{id}/delete with authToken
  Future<DeleteMenuItemResponse> deleteMenuItem({
    required String authToken,
    required String itemId,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.post(
        '${ApiEndpoints.menuItems}/$itemId/delete',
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
        final parsed = DeleteMenuItemResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to delete menu item.',
        );
      }
      throw const ApiException(
        message: 'Invalid delete menu item response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Executes POST /menu/items/{id}/sold-out with authToken
  Future<CreateMenuItemResponse> toggleMenuItemSoldOut({
    required String authToken,
    required String itemId,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.post(
        '${ApiEndpoints.menuItems}/$itemId/sold-out',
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
        final parsed = CreateMenuItemResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to update menu item availability.',
        );
      }
      throw const ApiException(
        message: 'Invalid sold-out response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }
}

