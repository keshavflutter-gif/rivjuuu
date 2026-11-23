import '../../models/customer/customer_profile_model.dart';
import '../../services/customer/customer_profile_service.dart';

abstract class CustomerProfileRepository {
  Future<CustomerProfileData> getProfile({required String authToken});
  Future<EditCustomerProfileResponse> updateProfile({
    required String authToken,
    required String fullName,
    String? avatarUrl,
  });
}

class DefaultCustomerProfileRepository implements CustomerProfileRepository {
  final CustomerProfileService _service;

  DefaultCustomerProfileRepository({CustomerProfileService? service})
      : _service = service ?? CustomerProfileService();

  @override
  Future<CustomerProfileData> getProfile({required String authToken}) async {
    return _service.getProfile(authToken: authToken);
  }

  @override
  Future<EditCustomerProfileResponse> updateProfile({
    required String authToken,
    required String fullName,
    String? avatarUrl,
  }) async {
    return _service.updateProfile(
      authToken: authToken,
      fullName: fullName,
      avatarUrl: avatarUrl,
    );
  }
}

