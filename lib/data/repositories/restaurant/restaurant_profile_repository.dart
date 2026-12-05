import '../../models/restaurant/restaurant_category_model.dart';
import '../../models/restaurant/restaurant_profile_model.dart';
import '../../services/restaurant/restaurant_profile_service.dart';

abstract class RestaurantProfileRepository {
  Future<RestaurantProfileData?> getRestaurantDetail({
    required String restaurantId,
    required String authToken,
    String locale = 'en',
  });

  Future<RestaurantProfileResponse> updateProfile({
    required String authToken,
    required UpdateRestaurantProfileRequest request,
  });

  Future<DeleteRestaurantImageResponse> deleteGalleryImage({
    required String imageId,
    required String authToken,
  });

  Future<List<RestaurantCategoryModel>> getCategories({String? locale});
}

class DefaultRestaurantProfileRepository
    implements RestaurantProfileRepository {
  final RestaurantProfileService _service;

  DefaultRestaurantProfileRepository({RestaurantProfileService? service})
      : _service = service ?? RestaurantProfileService();

  @override
  Future<RestaurantProfileData?> getRestaurantDetail({
    required String restaurantId,
    required String authToken,
    String locale = 'en',
  }) {
    return _service.getRestaurantDetail(
      restaurantId: restaurantId,
      authToken: authToken,
      locale: locale,
    );
  }

  @override
  Future<RestaurantProfileResponse> updateProfile({
    required String authToken,
    required UpdateRestaurantProfileRequest request,
  }) {
    return _service.updateProfile(authToken: authToken, request: request);
  }

  @override
  Future<DeleteRestaurantImageResponse> deleteGalleryImage({
    required String imageId,
    required String authToken,
  }) {
    return _service.deleteGalleryImage(
      imageId: imageId,
      authToken: authToken,
    );
  }

  @override
  Future<List<RestaurantCategoryModel>> getCategories({String? locale}) {
    return _service.getCategories(locale: locale);
  }
}

