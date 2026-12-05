import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exception.dart';
import '../../models/restaurant/menu_asset_api_model.dart';

class MenuAssetService {
  final ApiClient _apiClient;

  MenuAssetService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  String _cleanToken(String authToken) => authToken
      .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
      .trim();

  /// Executes POST /menu/assets with multipart/form-data (file) and authToken
  Future<UploadMenuAssetResponse> uploadMenuAsset({
    required String authToken,
    required String filePath,
  }) {
    return _sendMenuAssetFormData(
      authToken: authToken,
      endpoint: ApiEndpoints.menuAssets,
      filePath: filePath,
      fallbackError: 'Failed to upload menu asset.',
    );
  }

  /// Executes POST /menu/assets/{id} with multipart/form-data (file) and authToken
  Future<UploadMenuAssetResponse> updateMenuAsset({
    required String authToken,
    required String assetId,
    required String filePath,
  }) {
    return _sendMenuAssetFormData(
      authToken: authToken,
      endpoint: '${ApiEndpoints.menuAssets}/$assetId',
      filePath: filePath,
      fallbackError: 'Failed to update menu asset.',
    );
  }

  Future<UploadMenuAssetResponse> _sendMenuAssetFormData({
    required String authToken,
    required String endpoint,
    required String filePath,
    required String fallbackError,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final fileName = filePath.split(RegExp(r'[/\\]')).last;
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(
          filePath,
          filename: fileName.isNotEmpty ? fileName : 'menu_asset.jpg',
        ),
      });

      final response = await _apiClient.dio.post(
        endpoint,
        data: formData,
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
        final parsed = UploadMenuAssetResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty ? parsed.message : fallbackError,
        );
      }
      throw const ApiException(
        message: 'Invalid menu asset response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Executes POST /menu/assets/{id}/delete with authToken
  Future<DeleteMenuAssetResponse> deleteMenuAsset({
    required String authToken,
    required String assetId,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.post(
        '${ApiEndpoints.menuAssets}/$assetId/delete',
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
        final parsed = DeleteMenuAssetResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to delete menu asset.',
        );
      }
      throw const ApiException(
        message: 'Invalid delete menu asset response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Executes GET /menu/assets with authToken
  Future<MenuAssetListResponse> getMenuAssets({
    required String authToken,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.get(
        ApiEndpoints.menuAssets,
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
        final parsed = MenuAssetListResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to load menu assets.',
        );
      }
      throw const ApiException(
        message: 'Invalid menu asset list response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }
}

