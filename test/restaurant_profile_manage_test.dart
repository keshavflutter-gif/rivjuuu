import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivjuuu/core/storage/token_storage_service.dart';
import 'package:rivjuuu/data/models/restaurant/restaurant_category_model.dart';
import 'package:rivjuuu/data/models/restaurant/restaurant_profile_model.dart';
import 'package:rivjuuu/data/repositories/restaurant/restaurant_profile_repository.dart';
import 'package:rivjuuu/features/restaurant_profile/view/restaurant_profile_manage_page.dart';
import 'package:rivjuuu/features/restaurant_registration/location/service/location_picker_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeManageLocationService implements LocationPickerService {
  @override
  Future<GpsPositionResult> getCurrentGpsPosition() async =>
      const GpsPositionResult(latitude: 23.0225, longitude: 72.5714);

  @override
  Future<ReverseGeocodedAddress?> reverseGeocode(
    double latitude,
    double longitude,
  ) async =>
      const ReverseGeocodedAddress(
        address: 'CG Road, Navrangpura',
        city: 'Ahmedabad',
        postalCode: '380009',
        countryCode: 'IN',
        fullAddress: 'CG Road, Navrangpura, Ahmedabad, 380009',
      );

  @override
  Future<CoordinatesResult?> searchLocation(String query) async => null;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

class MockRestaurantProfileRepository implements RestaurantProfileRepository {
  final RestaurantProfileData? profileData;
  final List<RestaurantCategoryModel> categories;
  final FutureOr<RestaurantProfileResponse> Function(
    String authToken,
    UpdateRestaurantProfileRequest request,
  )? onUpdate;
  final FutureOr<DeleteRestaurantImageResponse> Function(
    String imageId,
    String authToken,
  )? onDeleteImage;

  MockRestaurantProfileRepository({
    this.profileData,
    this.categories = const [
      RestaurantCategoryModel(
        id: 'b7e2323a-90b3-4781-9642-2bf311a7eaa2',
        slug: 'burger',
        name: 'Burger',
      ),
      RestaurantCategoryModel(
        id: 'f47b6f52-53b3-4a10-a572-dc1687b37315',
        slug: 'italian',
        name: 'Italian',
      ),
    ],
    this.onUpdate,
    this.onDeleteImage,
  });

  @override
  Future<DeleteRestaurantImageResponse> deleteGalleryImage({
    required String imageId,
    required String authToken,
  }) async {
    if (onDeleteImage != null) {
      return await onDeleteImage!(imageId, authToken);
    }
    return DeleteRestaurantImageResponse(
      success: 1,
      message: 'Image deleted successfully',
      deletedId: imageId,
    );
  }

  @override
  Future<RestaurantProfileData?> getRestaurantDetail({
    required String restaurantId,
    required String authToken,
    String locale = 'en',
  }) async {
    return profileData;
  }

  @override
  Future<List<RestaurantCategoryModel>> getCategories({String? locale}) async {
    return categories;
  }

  @override
  Future<RestaurantProfileResponse> updateProfile({
    required String authToken,
    required UpdateRestaurantProfileRequest request,
  }) async {
    if (onUpdate != null) {
      return await onUpdate!(authToken, request);
    }
    return RestaurantProfileResponse(
      success: 1,
      message: 'Restaurant profile updated successfully',
      data: RestaurantProfileData(
        id: 'rest-1',
        restaurantName: request.restaurantName,
        categoryId: request.categoryId,
        category: RestaurantProfileCategoryRef(
          id: request.categoryId,
          name: request.categoryId == 'b7e2323a-90b3-4781-9642-2bf311a7eaa2'
              ? 'Burger'
              : 'Italian',
        ),
        description: request.description,
        address: request.address,
        completeness: const RestaurantCompletenessData(
          percentage: 100,
          message:
              'Your profile is 100% complete and ready for customer discovery!',
        ),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TokenStorageService.resetForTesting();
    SharedPreferences.setMockInitialValues({
      'auth_access_token': 'test_token',
      'auth_restaurant_id': 'rest-1',
      'auth_restaurant_name': 'Spice Garden',
      'auth_restaurant_category': 'Italian',
      'auth_restaurant_category_id': 'f47b6f52-53b3-4a10-a572-dc1687b37315',
      'auth_restaurant_address': 'CG Road, Ahmedabad',
      'auth_restaurant_city': 'Ahmedabad',
      'auth_restaurant_approval_status': 'APPROVED',
    });
  });

  group('RestaurantProfileModel Tests', () {
    test('deserializes POST /restaurant/profile response', () {
      final json = {
        'success': 1,
        'message': 'Restaurant profile updated successfully',
        'data': {
          'id': 'r-123',
          'restaurantName': 'Spice Garden',
          'name': 'Spice Garden',
          'slug': 'spice-garden',
          'description': 'Authentic Indian cuisine',
          'categoryId': 'b7e2323a-90b3-4781-9642-2bf311a7eaa2',
          'category': {
            'id': 'b7e2323a-90b3-4781-9642-2bf311a7eaa2',
            'name': 'Burger',
            'slug': 'burger',
          },
          'address': 'CG Road',
          'city': 'Ahmedabad',
          'postalCode': '380009',
          'countryCode': 'IN',
          'latitude': 23.0225,
          'longitude': 72.5714,
          'phone': '+919999999999',
          'approvalStatus': 'PENDING',
          'completeness': {
            'percentage': 100,
            'message':
                'Your profile is 100% complete and ready for customer discovery!',
            'missingFields': <String>[],
          },
        },
      };

      final parsed = RestaurantProfileResponse.fromJson(json);
      expect(parsed.isSuccess, isTrue);
      expect(parsed.data?.restaurantName, 'Spice Garden');
      expect(parsed.data?.category?.name, 'Burger');
      expect(parsed.data?.latitude, 23.0225);
      expect(parsed.data?.longitude, 72.5714);
      expect(parsed.data?.completeness?.percentage, 100);
    });

    test('deserializes DELETE /restaurant/images/{id} response', () {
      final json = {
        'success': 1,
        'message': 'Image deleted successfully',
        'data': {'id': '3311efc5-8138-42fb-8757-3afb97f85a10'},
      };
      final parsed = DeleteRestaurantImageResponse.fromJson(json);
      expect(parsed.isSuccess, isTrue);
      expect(parsed.message, 'Image deleted successfully');
      expect(parsed.deletedId, '3311efc5-8138-42fb-8757-3afb97f85a10');
    });
  });

  group('RestaurantProfileManagePage Tests', () {
    testWidgets(
        'displays logged-in restaurant details, loads categories, and calls POST /restaurant/profile on save',
        (tester) async {
      UpdateRestaurantProfileRequest? capturedReq;
      final completer = Completer<RestaurantProfileResponse>();

      final repo = MockRestaurantProfileRepository(
        onUpdate: (_, req) {
          capturedReq = req;
          return completer.future;
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          home: RestaurantProfileManagePage(
            restaurantProfileRepository: repo,
            locationPickerService: FakeManageLocationService(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Logged-in restaurant details displayed
      expect(find.text('Spice Garden'), findsWidgets);
      expect(find.text('CG Road, Ahmedabad'), findsOneWidget);

      // Tap Edit on Basic information
      await tester.tap(find.text('Edit').first);
      await tester.pumpAndSettle();

      // Change restaurant name & select Burger category from API list
      await tester.enterText(
        find.widgetWithText(TextField, 'Spice Garden'),
        'Spice Garden Updated',
      );
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Burger').last);
      await tester.pumpAndSettle();

      // Tap Save changes -> loader appears and API is called
      await tester.tap(find.text('Save changes'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(capturedReq?.restaurantName, 'Spice Garden Updated');
      expect(
        capturedReq?.categoryId,
        'b7e2323a-90b3-4781-9642-2bf311a7eaa2',
      );

      completer.complete(
        RestaurantProfileResponse(
          success: 1,
          message: 'Restaurant profile updated successfully',
          data: RestaurantProfileData(
            id: 'r-1',
            restaurantName: 'Spice Garden Updated',
            categoryId: 'b7e2323a-90b3-4781-9642-2bf311a7eaa2',
            category: const RestaurantProfileCategoryRef(
              id: 'b7e2323a-90b3-4781-9642-2bf311a7eaa2',
              name: 'Burger',
            ),
            address: 'CG Road, Ahmedabad',
            completeness: const RestaurantCompletenessData(percentage: 100),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Spice Garden Updated'), findsWidgets);
      expect(find.text('Restaurant profile updated successfully'), findsWidgets);
    });
  });
}

