import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exception.dart';
import '../../models/customer/customer_profile_model.dart';

class CustomerProfileService {
  final ApiClient _apiClient;

  CustomerProfileService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  /// Executes GET /customer/profile with authToken
  Future<CustomerProfileData> getProfile({required String authToken}) async {
    try {
      final cleanToken = authToken
          .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
          .trim();

      final response = await _apiClient.dio.get(
        ApiEndpoints.customerProfile,
        options: Options(
          headers: {
            if (cleanToken.isNotEmpty) ...{
              'Authorization': 'Bearer $cleanToken',
              'authToken': cleanToken,
            },
          },
        ),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = CustomerProfileResponse.fromJson(data);
        if (parsed.isSuccess && parsed.data != null) {
          return parsed.data!;
        } else {
          throw ApiException(
            message: parsed.message.isNotEmpty
                ? parsed.message
                : 'Failed to retrieve customer profile.',
          );
        }
      } else {
        throw const ApiException(
          message: 'Invalid profile response format from server.',
        );
      }
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Executes POST /customer/profile to edit customer profile
  Future<EditCustomerProfileResponse> updateProfile({
    required String authToken,
    required String fullName,
    String? avatarUrl,
  }) async {
    try {
      final cleanToken = authToken
          .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
          .trim();

      final body = <String, dynamic>{'fullName': fullName};
      if (avatarUrl != null) {
        body['avatarUrl'] = avatarUrl;
      }

      final response = await _apiClient.dio.post(
        ApiEndpoints.customerProfile,
        data: body,
        options: Options(
          headers: {
            if (cleanToken.isNotEmpty) ...{
              'Authorization': 'Bearer $cleanToken',
              'authToken': cleanToken,
            },
          },
        ),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        final parsed = EditCustomerProfileResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        } else {
          throw ApiException(
            message: parsed.message.isNotEmpty
                ? parsed.message
                : 'Failed to update customer profile.',
          );
        }
      } else {
        throw const ApiException(
          message: 'Invalid response format from server.',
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

