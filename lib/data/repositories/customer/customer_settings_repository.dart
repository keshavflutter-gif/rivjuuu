import '../../models/customer/customer_settings_model.dart';
import '../../services/customer/customer_settings_service.dart';

abstract class CustomerSettingsRepository {
  Future<CustomerSettingsData> getSettings({required String authToken});

  Future<CustomerSettingsResponse> updateSettings({
    required String authToken,
    required UpdateCustomerSettingsRequest request,
  });
}

class DefaultCustomerSettingsRepository implements CustomerSettingsRepository {
  final CustomerSettingsService _service;

  DefaultCustomerSettingsRepository({CustomerSettingsService? service})
      : _service = service ?? CustomerSettingsService();

  @override
  Future<CustomerSettingsData> getSettings({required String authToken}) {
    return _service.getSettings(authToken: authToken);
  }

  @override
  Future<CustomerSettingsResponse> updateSettings({
    required String authToken,
    required UpdateCustomerSettingsRequest request,
  }) {
    return _service.updateSettings(authToken: authToken, request: request);
  }
}

