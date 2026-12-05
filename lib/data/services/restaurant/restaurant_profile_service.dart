import 'dart:io';
import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exception.dart';
import '../../models/restaurant/restaurant_category_model.dart';
import '../../models/restaurant/restaurant_profile_model.dart';
import 'restaurant_service.dart';

class RestaurantProfileService {
  final ApiClient _apiClient;
  final RestaurantService _restaurantService;

  RestaurantProfileService({
    ApiClient? apiClient,
    RestaurantService? restaurantService,
  })  : _apiClient = apiClient ?? ApiClient(),
        _restaurantService = restaurantService ?? RestaurantService();

  String _cleanToken(String authToken) => authToken
      .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
      .trim();

  /// Executes GET /restaurant/{id}?locale={locale} with authToken
  Future<RestaurantProfileData?> getRestaurantDetail({
    required String restaurantId,
    required String authToken,
    String locale = 'en',
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.get(
        '/restaurant/$restaurantId',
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
        final parsed = RestaurantProfileResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed.data;
        }
      }
      return null;
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  bool _isLocalFile(String path) {
    final trimmed = path.trim();
    if (trimmed.isEmpty) return false;
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return false;
    }
    return File(trimmed).existsSync();
  }

  String _fileName(String path) =>
      path.replaceAll('\\', '/').split('/').last;

  /// Executes POST /restaurant/profile with authToken (multipart when local files are attached)
  Future<RestaurantProfileResponse> updateProfile({
    required String authToken,
    required UpdateRestaurantProfileRequest request,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final hasLocalCover = _isLocalFile(request.coverImage);
      final hasLocalProfile = _isLocalFile(request.profileImage);
      final localImages = request.images.where(_isLocalFile).toList();
      final isMultipart =
          hasLocalCover || hasLocalProfile || localImages.isNotEmpty;

      final dynamic payload;
      if (isMultipart) {
        final map = <String, dynamic>{
          'restaurantName': request.restaurantName,
          if (request.categoryId.isNotEmpty) 'categoryId': request.categoryId,
          'address': request.address,
          if (request.city.isNotEmpty) 'city': request.city,
          if (request.postalCode.isNotEmpty) 'postalCode': request.postalCode,
          if (request.countryCode.isNotEmpty)
            'countryCode': request.countryCode,
          if (request.latitude != null)
            'latitude': request.latitude.toString(),
          if (request.longitude != null)
            'longitude': request.longitude.toString(),
          'description': request.description,
          if (request.phone.isNotEmpty) 'phone': request.phone,
        };

        if (hasLocalCover) {
          map['coverImage'] = await MultipartFile.fromFile(
            request.coverImage.trim(),
            filename: _fileName(request.coverImage.trim()),
          );
        } else if (request.coverImage.isNotEmpty) {
          map['coverImage'] = request.coverImage;
        }

        if (hasLocalProfile) {
          map['profileImage'] = await MultipartFile.fromFile(
            request.profileImage.trim(),
            filename: _fileName(request.profileImage.trim()),
          );
        } else if (request.profileImage.isNotEmpty) {
          map['profileImage'] = request.profileImage;
        }

        if (localImages.isNotEmpty) {
          map['images'] = await Future.wait(
            localImages.map(
              (p) => MultipartFile.fromFile(
                p.trim(),
                filename: _fileName(p.trim()),
              ),
            ),
          );
        }

        payload = FormData.fromMap(map);
      } else {
        payload = request.toJson();
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.restaurantProfile,
        data: payload,
        options: Options(
          contentType: isMultipart ? 'multipart/form-data' : 'application/json',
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
        final parsed = RestaurantProfileResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to update restaurant profile.',
        );
      }
      throw const ApiException(
        message: 'Invalid restaurant profile response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Executes DELETE /restaurant/images/{id} with authToken
  Future<DeleteRestaurantImageResponse> deleteGalleryImage({
    required String imageId,
    required String authToken,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.delete(
        '/restaurant/images/$imageId',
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
        final parsed = DeleteRestaurantImageResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to delete image.',
        );
      }
      throw const ApiException(
        message: 'Invalid delete image response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Executes GET /restaurant-category
  Future<List<RestaurantCategoryModel>> getCategories({String? locale}) {
    return _restaurantService.getCategories(locale: locale);
  }
}

