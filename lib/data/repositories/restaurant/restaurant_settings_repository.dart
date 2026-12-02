import '../../models/restaurant/restaurant_settings_model.dart';
import '../../services/restaurant/restaurant_settings_service.dart';

abstract class RestaurantSettingsRepository {
  Future<RestaurantSettingsResponse> updateSettings({
    required String authToken,
    required UpdateRestaurantSettingsRequest request,
  });
}

class DefaultRestaurantSettingsRepository
    implements RestaurantSettingsRepository {
  final RestaurantSettingsService _service;

  DefaultRestaurantSettingsRepository({RestaurantSettingsService? service})
      : _service = service ?? RestaurantSettingsService();

  @override
  Future<RestaurantSettingsResponse> updateSettings({
    required String authToken,
    required UpdateRestaurantSettingsRequest request,
  }) {
    return _service.updateSettings(authToken: authToken, request: request);
  }
}

