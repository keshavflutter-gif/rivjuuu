import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exception.dart';
import '../../models/restaurant/restaurant_category_model.dart';

class CategoryService {
  final ApiClient _apiClient;

  CategoryService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  /// Executes GET /restaurant-category
  Future<List<RestaurantCategoryModel>> getCategories({String? locale}) async {
    try {
      final response = await _apiClient.dio.get(
        ApiEndpoints.restaurantCategory,
        queryParameters: {
          if (locale != null && locale.isNotEmpty) 'locale': locale,
        },
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = RestaurantCategoriesResponse.fromJson(data);
        return parsed.data;
      } else if (data is List) {
        return data
            .whereType<Map<String, dynamic>>()
            .map(RestaurantCategoryModel.fromJson)
            .toList();
      } else {
        throw const ApiException(
          message: 'Invalid category response format from server.',
        );
      }
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }
}

