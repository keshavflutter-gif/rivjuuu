import 'package:dio/dio.dart';
import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import '../../../core/api/api_exception.dart';
import '../../models/customer/customer_settings_model.dart';

class CustomerSettingsService {
  final ApiClient _apiClient;

  CustomerSettingsService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  String _cleanToken(String authToken) => authToken
      .replaceFirst(RegExp(r'^Bearer\s+', caseSensitive: false), '')
      .trim();

  /// Executes GET /customer/settings with authToken
  Future<CustomerSettingsData> getSettings({required String authToken}) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.get(
        ApiEndpoints.customerSettings,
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
        final parsed = CustomerSettingsResponse.fromJson(data);
        if (parsed.isSuccess && parsed.data != null) {
          return parsed.data!;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to retrieve customer settings.',
        );
      }
      throw const ApiException(
        message: 'Invalid settings response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }

  /// Executes POST /customer/settings with authToken
  Future<CustomerSettingsResponse> updateSettings({
    required String authToken,
    required UpdateCustomerSettingsRequest request,
  }) async {
    try {
      final token = _cleanToken(authToken);
      final response = await _apiClient.dio.post(
        ApiEndpoints.customerSettings,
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
        final parsed = CustomerSettingsResponse.fromJson(data);
        if (parsed.isSuccess) {
          return parsed;
        }
        throw ApiException(
          message: parsed.message.isNotEmpty
              ? parsed.message
              : 'Failed to update customer settings.',
        );
      }
      throw const ApiException(
        message: 'Invalid settings response format from server.',
      );
    } on DioException catch (dioError) {
      throw ApiException.fromDioException(dioError);
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException(message: e.toString());
    }
  }
}

