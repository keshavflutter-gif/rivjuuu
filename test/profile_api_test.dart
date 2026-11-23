import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivjuuu/core/storage/token_storage_service.dart';
import 'package:rivjuuu/data/models/customer/customer_profile_model.dart';
import 'package:rivjuuu/data/repositories/customer/customer_profile_repository.dart';
import 'package:rivjuuu/features/profile/bloc/profile_bloc.dart';
import 'package:rivjuuu/features/profile/bloc/profile_event.dart';
import 'package:rivjuuu/features/profile/models/user_profile_model.dart';
import 'package:rivjuuu/features/profile/view/edit_profile_view.dart';
import 'package:rivjuuu/features/profile/view/profile_page.dart';
import 'package:rivjuuu/features/profile/widgets/profile_header_widget.dart';
import 'package:rivjuuu/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockCustomerProfileRepository implements CustomerProfileRepository {
  final CustomerProfileData? mockData;
  final FutureOr<CustomerProfileData> Function()? onFetch;
  final FutureOr<EditCustomerProfileResponse> Function(String, String, String?)? onUpdate;
  final bool shouldThrow;

  MockCustomerProfileRepository({
    this.mockData,
    this.onFetch,
    this.onUpdate,
    this.shouldThrow = false,
  });

  @override
  Future<CustomerProfileData> getProfile({required String authToken}) async {
    if (shouldThrow) {
      throw Exception('Network or Auth Error');
    }
    if (onFetch != null) {
      return await onFetch!();
    }
    return mockData ?? const CustomerProfileData();
  }

  @override
  Future<EditCustomerProfileResponse> updateProfile({
    required String authToken,
    required String fullName,
    String? avatarUrl,
  }) async {
    if (shouldThrow) {
      throw Exception('Network or Auth Error');
    }
    if (onUpdate != null) {
      return await onUpdate!(authToken, fullName, avatarUrl);
    }
    return EditCustomerProfileResponse(
      success: 1,
      message: 'Customer profile updated successfully',
      data: EditCustomerProfileData(
        id: 'c-12345',
        email: 'keshavhardik@yopmail.com',
        fullName: fullName,
        avatarUrl: avatarUrl,
        updatedAt: '2026-11-23T12:00:00Z',
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Customer Profile API Response Deserialization Tests', () {
    test('deserializes GET /customer/profile API response structure properly', () {
      final json = {
        "success": 1,
        "message": "Customer profile retrieved successfully",
        "data": {
          "id": "c-12345",
          "email": "keshavhardik@yopmail.com",
          "firstName": "Keshav",
          "lastName": "Hardik",
          "fullName": "Keshav Hardik",
          "initials": "KH",
          "displayName": "Keshav Hardik",
          "phone": "+36301234567",
          "role": "CUSTOMER",
          "status": "ACTIVE",
          "avatarUrl": "https://example.com/avatar.jpg",
          "bio": "Food enthusiast",
          "joinedAt": "2026-11-14T09:55:33.245Z",
          "activity": {
            "couponHistoryCount": 12,
            "myRewardsCount": 4,
            "myGiveawaysCount": 2,
            "myReviewsCount": 8,
            "favoriteRestaurantsCount": 9,
            "favoriteCouponsCount": 7,
            "totalVisitsCount": 15
          },
          "social": {
            "friendsCount": 45,
            "friendRequestsCount": 3
          },
          "latestVisit": null,
          "privacy": {
            "profileVisibility": "PUBLIC",
            "visitVisibility": "FRIENDS_ONLY",
            "reviewVisibility": "PUBLIC",
            "hideLatestVisit": false
          }
        }
      };

      final response = CustomerProfileResponse.fromJson(json);
      expect(response.success, 1);
      expect(response.isSuccess, true);
      expect(response.data, isNotNull);

      final data = response.data!;
      expect(data.id, 'c-12345');
      expect(data.email, 'keshavhardik@yopmail.com');
      expect(data.fullName, 'Keshav Hardik');
      expect(data.initials, 'KH');
      expect(data.displayName, 'Keshav Hardik');
      expect(data.avatarUrl, 'https://example.com/avatar.jpg');
      expect(data.activity.myReviewsCount, 8);
      expect(data.activity.favoriteRestaurantsCount, 9);
      expect(data.activity.favoriteCouponsCount, 7);
      expect(data.social.friendsCount, 45);
      expect(data.social.friendRequestsCount, 3);
    });

    test('UserProfileModel maps from CustomerProfileData and replaces mock data', () {
      const data = CustomerProfileData(
        id: 'user-99',
        email: 'john.doe@example.com',
        firstName: 'John',
        lastName: 'Doe',
        fullName: 'John Doe',
        initials: 'JD',
        avatarUrl: null,
        activity: CustomerActivityData(
          myReviewsCount: 15,
          favoriteRestaurantsCount: 11,
          favoriteCouponsCount: 8,
          couponHistoryCount: 5,
        ),
        social: CustomerSocialData(
          friendsCount: 50,
          friendRequestsCount: 4,
        ),
      );

      final model = UserProfileModel.fromCustomerProfileData(data);
      expect(model.name, 'John Doe');
      expect(model.email, 'john.doe@example.com');
      expect(model.initials, 'JD');
      expect(model.reviewCount, 15);
      expect(model.favoriteRestaurantCount, 11);
      expect(model.favoriteCouponCount, 8);
      expect(model.friendsCount, 50);
      expect(model.friendRequestsCount, 4);
      expect(model.couponHistoryCount, 5);
    });
  });

  group('ProfileBloc Customer Profile API Integration Tests', () {
    test('fetches live profile via API using authToken and updates state', () async {
      TokenStorageService.resetForTesting();
      SharedPreferences.setMockInitialValues({
        'auth_access_token': 'mock_jwt_token_123',
        'auth_user_email': 'default@example.com',
        'auth_user_display_name': 'Default Name',
      });

      final mockRepo = MockCustomerProfileRepository(
        mockData: const CustomerProfileData(
          id: 'cust-1',
          email: 'live.customer@yopmail.com',
          firstName: 'Live',
          lastName: 'Customer',
          fullName: 'Live Customer',
          initials: 'LC',
          displayName: 'Live Customer',
          activity: CustomerActivityData(
            myReviewsCount: 10,
            favoriteRestaurantsCount: 8,
            favoriteCouponsCount: 4,
          ),
          social: CustomerSocialData(
            friendsCount: 25,
            friendRequestsCount: 1,
          ),
        ),
      );

      final bloc = ProfileBloc(customerProfileRepository: mockRepo);
      bloc.add(const ProfileLoaded());

      await Future.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.profile.name, 'Live Customer');
      expect(bloc.state.profile.email, 'live.customer@yopmail.com');
      expect(bloc.state.profile.initials, 'LC');
      expect(bloc.state.profile.reviewCount, 10);
      expect(bloc.state.profile.favoriteRestaurantCount, 8);
      expect(bloc.state.profile.favoriteCouponCount, 4);
      expect(bloc.state.profile.friendsCount, 25);
      expect(bloc.state.profile.friendRequestsCount, 1);
      expect(bloc.state.isLoading, false);

      await bloc.close();
    });

    test('falls back gracefully to local storage if API call fails', () async {
      TokenStorageService.resetForTesting();
      SharedPreferences.setMockInitialValues({
        'auth_access_token': 'bad_token',
        'auth_user_email': 'cached@example.com',
        'auth_user_display_name': 'Cached User',
      });

      final mockRepo = MockCustomerProfileRepository(shouldThrow: true);
      final bloc = ProfileBloc(customerProfileRepository: mockRepo);
      bloc.add(const ProfileLoaded());

      await Future.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.profile.name, 'Cached User');
      expect(bloc.state.profile.email, 'cached@example.com');
      expect(bloc.state.profile.initials, 'CU');
      expect(bloc.state.isLoading, false);

      await bloc.close();
    });
  });

  group('ProfilePage & ProfileView UI & Pull-to-Refresh Tests', () {
    testWidgets('shows CircularProgressIndicator while customer profile loads and replaces it upon completion', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      TokenStorageService.resetForTesting();
      SharedPreferences.setMockInitialValues({
        'auth_access_token': 'test_token',
      });

      final completer = Completer<CustomerProfileData>();
      final mockRepo = MockCustomerProfileRepository(
        onFetch: () => completer.future,
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: ProfilePage(customerProfileRepository: mockRepo),
        ),
      );

      // Immediately after initial pump, CircularProgressIndicator must be displayed
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(ProfileHeaderWidget), findsNothing);

      // Complete the API call
      completer.complete(
        const CustomerProfileData(
          id: 'cust-async',
          email: 'async.user@example.com',
          fullName: 'Async User',
          initials: 'AU',
        ),
      );

      // Settle animations and asynchronous events
      await tester.pumpAndSettle();

      // CircularProgressIndicator is removed, profile content is rendered
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byType(ProfileHeaderWidget), findsOneWidget);
      expect(find.text('Async User'), findsOneWidget);
      expect(find.text('async.user@example.com'), findsOneWidget);
    });

    testWidgets('renders live customer details and activity counts on ProfilePage', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      TokenStorageService.resetForTesting();
      SharedPreferences.setMockInitialValues({
        'auth_access_token': 'valid_token',
      });

      final mockRepo = MockCustomerProfileRepository(
        mockData: const CustomerProfileData(
          id: 'cust-101',
          email: 'alex.varga@test.com',
          firstName: 'Alex',
          lastName: 'Varga',
          fullName: 'Alex Varga',
          initials: 'AV',
          activity: CustomerActivityData(
            myReviewsCount: 14,
            favoriteRestaurantsCount: 7,
            favoriteCouponsCount: 2,
          ),
          social: CustomerSocialData(
            friendsCount: 19,
            friendRequestsCount: 5,
          ),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: ProfilePage(customerProfileRepository: mockRepo),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(ProfileHeaderWidget), findsOneWidget);
      expect(find.text('Alex Varga'), findsOneWidget);
      expect(find.text('alex.varga@test.com'), findsOneWidget);
      expect(find.text('AV'), findsOneWidget);

      // Verify live badge counts from activity & social
      expect(find.text('14'), findsOneWidget); // reviews
      expect(find.text('7'), findsOneWidget);  // favorite restaurants
      expect(find.text('2'), findsOneWidget);  // favorite coupons
      expect(find.text('19'), findsOneWidget); // friends
      expect(find.text('5'), findsOneWidget);  // friend requests
    });

    testWidgets('Pull to refresh on ProfilePage triggers refresh and reloads customer profile', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      TokenStorageService.resetForTesting();
      SharedPreferences.setMockInitialValues({
        'auth_access_token': 'refresh_token_test',
      });

      int fetchCount = 0;
      final mockRepo = MockCustomerProfileRepository(
        onFetch: () {
          fetchCount++;
          if (fetchCount == 1) {
            return const CustomerProfileData(
              email: 'initial@test.com',
              fullName: 'Initial Name',
              initials: 'IN',
              activity: CustomerActivityData(myReviewsCount: 1),
            );
          } else {
            return const CustomerProfileData(
              email: 'updated@test.com',
              fullName: 'Updated Name',
              initials: 'UN',
              activity: CustomerActivityData(myReviewsCount: 9),
            );
          }
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: ProfilePage(customerProfileRepository: mockRepo),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.text('Initial Name'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);

      // Perform pull-to-refresh
      await tester.fling(find.byType(SingleChildScrollView), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      expect(fetchCount >= 2, true);
      expect(find.text('Updated Name'), findsOneWidget);
      expect(find.text('updated@test.com'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
    });
  });

  group('Edit Customer Profile API (POST /customer/profile) Tests', () {
    test('deserializes POST /customer/profile response properly', () {
      final json = {
        "success": 1,
        "message": "Customer profile updated successfully",
        "data": {
          "id": "cust-9988",
          "email": "keshavhardik@yopmail.com",
          "fullName": "Keshav Hardik Updated",
          "avatarUrl": "https://server.keshavinfotechdemo2.com/avatar.png",
          "updatedAt": "2026-11-23T12:30:00.000Z"
        }
      };

      final response = EditCustomerProfileResponse.fromJson(json);
      expect(response.success, 1);
      expect(response.isSuccess, true);
      expect(response.message, 'Customer profile updated successfully');
      expect(response.data, isNotNull);
      expect(response.data!.id, 'cust-9988');
      expect(response.data!.email, 'keshavhardik@yopmail.com');
      expect(response.data!.fullName, 'Keshav Hardik Updated');
      expect(response.data!.avatarUrl, 'https://server.keshavinfotechdemo2.com/avatar.png');
      expect(response.data!.updatedAt, '2026-11-23T12:30:00.000Z');
    });

    test('ProfileBloc triggers updateProfile and updates state with new data', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_access_token', 'valid-jwt-token');
      final storage = await TokenStorageService.getInstance(prefs: prefs);

      bool updateCalled = false;
      String? passedToken;
      String? passedName;

      final mockRepo = MockCustomerProfileRepository(
        onUpdate: (token, name, avatar) {
          updateCalled = true;
          passedToken = token;
          passedName = name;
          return EditCustomerProfileResponse(
            success: 1,
            message: 'Customer profile updated successfully',
            data: EditCustomerProfileData(
              id: 'c-12345',
              email: 'test@example.com',
              fullName: name,
              avatarUrl: avatar,
            ),
          );
        },
      );

      final bloc = ProfileBloc(
        tokenStorageService: storage,
        customerProfileRepository: mockRepo,
      );
      addTearDown(() async => await bloc.close());

      final completer = Completer<String>();
      bloc.add(ProfileNameUpdated('John Doe', completer: completer));

      final result = await completer.future;
      expect(result, 'Customer profile updated successfully');
      expect(updateCalled, true);
      expect(passedToken, 'valid-jwt-token');
      expect(passedName, 'John Doe');
      expect(bloc.state.profile.name, 'John Doe');
      expect(bloc.state.profile.initials, 'JD');
      expect(bloc.state.isSavedSuccess, true);

      await bloc.close();
    });

    testWidgets('EditProfileView displays top snackbar matching .toast-ok when saved',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final prefs = await SharedPreferences.getInstance();
      final storage = await TokenStorageService.getInstance(prefs: prefs);
      final mockRepo = MockCustomerProfileRepository();
      final bloc = ProfileBloc(
        tokenStorageService: storage,
        customerProfileRepository: mockRepo,
      );
      addTearDown(() async => await bloc.close());

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(
            body: Builder(
              builder: (ctx) => Center(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(ctx).push(
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: bloc,
                          child: const Scaffold(body: EditProfileView()),
                        ),
                      ),
                    );
                  },
                  child: const Text('Open Edit'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Open EditProfileView
      await tester.tap(find.text('Open Edit'));
      await tester.pumpAndSettle();

      expect(find.byType(EditProfileView), findsOneWidget);
      expect(find.text('Save changes'), findsOneWidget);

      // Enter new name and save
      await tester.enterText(find.byType(TextField), 'Alex Smith');
      await tester.tap(find.text('Save changes'));
      await tester.pump();

      // Verify top snackbar is displayed with check circle and "Profile updated"
      expect(find.text('Profile updated'), findsWidgets);
      expect(find.byIcon(Icons.check_circle_outline_rounded), findsWidgets);

      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();

      // Screen is popped back and bloc has updated name
      expect(find.text('Open Edit'), findsOneWidget);
      expect(bloc.state.profile.name, 'Alex Smith');
      expect(bloc.state.profile.initials, 'AS');
    });
  });
}
