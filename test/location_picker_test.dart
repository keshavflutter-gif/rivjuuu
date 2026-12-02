import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivjuuu/data/models/restaurant/restaurant_category_model.dart';
import 'package:rivjuuu/data/models/restaurant/restaurant_register_request.dart';
import 'package:rivjuuu/data/models/restaurant/restaurant_register_response.dart';
import 'package:rivjuuu/data/services/restaurant/restaurant_service.dart';
import 'package:rivjuuu/features/restaurant_registration/bloc/restaurant_signup_bloc.dart';
import 'package:rivjuuu/features/restaurant_registration/bloc/restaurant_signup_event.dart';
import 'package:rivjuuu/features/restaurant_registration/bloc/restaurant_signup_state.dart';
import 'package:rivjuuu/features/restaurant_registration/location/bloc/location_picker_bloc.dart';
import 'package:rivjuuu/features/restaurant_registration/location/bloc/location_picker_event.dart';
import 'package:rivjuuu/features/restaurant_registration/location/models/picked_location_model.dart';
import 'package:rivjuuu/features/restaurant_registration/location/service/location_picker_service.dart';
import 'package:rivjuuu/features/restaurant_registration/location/view/select_restaurant_location_page.dart';
import 'package:rivjuuu/features/restaurant_registration/repository/restaurant_signup_repository.dart';

class FakeLocationPickerService implements LocationPickerService {
  GpsPositionResult gpsResult;
  ReverseGeocodedAddress? geocodeResult;
  CoordinatesResult? searchResult;

  FakeLocationPickerService({
    this.gpsResult = const GpsPositionResult(
      latitude: 23.0225,
      longitude: 72.5714,
    ),
    this.geocodeResult = const ReverseGeocodedAddress(
      address: 'CG Road, Navrangpura',
      city: 'Ahmedabad',
      postalCode: '380009',
      countryCode: 'IN',
      fullAddress: 'CG Road, Navrangpura, Ahmedabad, 380009, India',
    ),
    this.searchResult = const CoordinatesResult(
      latitude: 22.3039,
      longitude: 70.8022,
    ),
  });

  @override
  Future<GpsPositionResult> getCurrentGpsPosition() async => gpsResult;

  @override
  Future<ReverseGeocodedAddress?> reverseGeocode(
    double latitude,
    double longitude,
  ) async =>
      geocodeResult;

  @override
  Future<CoordinatesResult?> searchLocation(String query) async => searchResult;

  @override
  Future<bool> openAppSettings() async => true;

  @override
  Future<bool> openLocationSettings() async => true;
}

class CapturingRestaurantService extends RestaurantService {
  RestaurantRegisterRequest? capturedRequest;

  @override
  Future<RestaurantRegisterResponse> registerRestaurant(
    RestaurantRegisterRequest request,
  ) async {
    capturedRequest = request;
    return const RestaurantRegisterResponse(
      success: 1,
      message:
          'Restaurant application submitted successfully and is pending approval',
      userId: 'u-1',
      restaurantId: 'r-1',
      approvalStatus: 'PENDING',
    );
  }

  @override
  Future<List<RestaurantCategoryModel>> getCategories({String? locale}) async =>
      const [];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocationPickerBloc Tests', () {
    test('initializes with current GPS and reverse geocodes address', () async {
      final service = FakeLocationPickerService();
      final bloc = LocationPickerBloc(service: service);

      bloc.add(const LocationPickerInitialized());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.hasValidSelection, isTrue);
      expect(bloc.state.selectedLatitude, 23.0225);
      expect(bloc.state.selectedLongitude, 72.5714);
      expect(bloc.state.address, 'CG Road, Navrangpura');
      expect(bloc.state.city, 'Ahmedabad');
      expect(bloc.state.postalCode, '380009');
      expect(bloc.state.countryCode, 'IN');
      expect(bloc.state.permissionIssue, isNull);
      await bloc.close();
    });

    test(
        'permission denied shows non-blocking message and allows manual selection',
        () async {
      final service = FakeLocationPickerService(
        gpsResult: const GpsPositionResult(
          issue: LocationPermissionIssue.denied,
          errorMessage: 'Permission denied',
        ),
      );
      final bloc = LocationPickerBloc(service: service);

      bloc.add(const LocationPickerInitialized());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.permissionIssue, LocationPermissionIssue.denied);
      expect(bloc.state.statusMessage, 'Permission denied');
      expect(bloc.state.hasValidSelection, isFalse);

      // Manual tap / marker drag still works
      bloc.add(const MapLocationSelected(
        latitude: 19.0760,
        longitude: 72.8777,
      ));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.hasValidSelection, isTrue);
      expect(bloc.state.selectedLatitude, 19.0760);
      expect(bloc.state.selectedLongitude, 72.8777);
      await bloc.close();
    });

    test('reverse geocoding failure preserves coordinates without fake address',
        () async {
      final service = FakeLocationPickerService(geocodeResult: null);
      final bloc = LocationPickerBloc(service: service);

      bloc.add(const MapLocationSelected(
        latitude: 12.9716,
        longitude: 77.5946,
      ));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.hasValidSelection, isTrue);
      expect(bloc.state.selectedLatitude, 12.9716);
      expect(bloc.state.selectedLongitude, 77.5946);
      expect(bloc.state.address, isNull);
      expect(bloc.state.fullAddress, isNull);
      await bloc.close();
    });

    test('search updates coordinates and reverse geocodes', () async {
      final service = FakeLocationPickerService();
      final bloc = LocationPickerBloc(service: service);

      bloc.add(const LocationSearchSubmitted('Rajkot'));
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.selectedLatitude, 22.3039);
      expect(bloc.state.selectedLongitude, 70.8022);
      expect(bloc.state.cameraUpdateSeq, 1);
      await bloc.close();
    });
  });

  group('RestaurantSignupBloc Location Validation & API Payload Tests', () {
    test('Step 2 validation requires valid selected location', () async {
      final bloc = RestaurantSignupBloc(
        initialState: const RestaurantSignupState(
          currentStepIndex: 1,
          restaurantName: 'Test Kitchen',
          restaurantCategory: 'Italian',
          categoryId: 'cat-1',
          restaurantAddress: '123 Main St',
        ),
      );

      bloc.add(const NextStepRequested());
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(bloc.state.currentStepIndex, 1);
      expect(
        bloc.state.validationErrors['restaurantLocation'],
        'Please select restaurant location on the map',
      );
      await bloc.close();
    });

    test(
        'RestaurantLocationChanged does not overwrite existing address if geocoding is empty',
        () async {
      final bloc = RestaurantSignupBloc(
        initialState: const RestaurantSignupState(
          restaurantAddress: 'Manual Street 42',
        ),
      );

      bloc.add(const RestaurantLocationChanged(
        latitude: 28.6139,
        longitude: 77.2090,
        locationLabel: '28.613900, 77.209000',
        address: null,
      ));
      await Future<void>.delayed(const Duration(milliseconds: 30));

      expect(bloc.state.restaurantAddress, 'Manual Street 42');
      expect(bloc.state.latitude, 28.6139);
      expect(bloc.state.longitude, 77.2090);
      await bloc.close();
    });

    test(
        'SubmitApplicationRequested sends exact selected latitude, longitude, city, postalCode, countryCode',
        () async {
      final service = CapturingRestaurantService();
      final repo = DefaultRestaurantSignupRepository(service: service);

      final bloc = RestaurantSignupBloc(
        repository: repo,
        initialState: const RestaurantSignupState(
          currentStepIndex: 3,
          ownerName: 'Hardik Patel',
          email: 'hardik@example.com',
          password: 'Password123!',
          confirmPassword: 'Password123!',
          restaurantName: 'Spice Villa',
          restaurantCategory: 'Indian',
          categoryId: 'cat-indian-1',
          restaurantAddress: 'CG Road',
          city: 'Ahmedabad',
          postalCode: '380009',
          countryCode: 'IN',
          latitude: 23.0225,
          longitude: 72.5714,
          businessDetails: 'Authentic Indian dining',
          supportingDocument: 'https://example.com/doc.pdf',
          termsAccepted: true,
        ),
      );

      bloc.add(const SubmitApplicationRequested());
      await Future<void>.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.isSuccess, isTrue);
      expect(service.capturedRequest, isNotNull);
      final json = service.capturedRequest!.toJson();
      expect(json['latitude'], '23.0225');
      expect(json['longitude'], '72.5714');
      expect(json['city'], 'Ahmedabad');
      expect(json['postalCode'], '380009');
      expect(json['countryCode'], 'IN');
      expect(json['categoryId'], 'cat-indian-1');
      expect(json['businessDetail'], 'Authentic Indian dining');
      expect(json['documentUrl'], 'https://example.com/doc.pdf');
      await bloc.close();
    });
  });

  group('SelectRestaurantLocationPage Widget Test', () {
    testWidgets('renders map picker UI and returns PickedLocation on Confirm',
        (tester) async {
      final service = FakeLocationPickerService();
      PickedLocation? returnedLocation;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    returnedLocation =
                        await Navigator.of(context).push<PickedLocation>(
                      MaterialPageRoute(
                        builder: (_) => SelectRestaurantLocationPage(
                          locationPickerService: service,
                        ),
                      ),
                    );
                  },
                  child: const Text('Open Picker'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Picker'));
      await tester.pumpAndSettle();

      expect(find.text('Select restaurant location'), findsOneWidget);
      expect(find.text('23.022500'), findsOneWidget);
      expect(find.text('72.571400'), findsOneWidget);
      expect(find.text('Confirm Location'), findsOneWidget);

      await tester.tap(find.text('Confirm Location'));
      await tester.pumpAndSettle();

      expect(returnedLocation, isNotNull);
      expect(returnedLocation!.latitude, 23.0225);
      expect(returnedLocation!.longitude, 72.5714);
      expect(returnedLocation!.city, 'Ahmedabad');
    });
  });
}

