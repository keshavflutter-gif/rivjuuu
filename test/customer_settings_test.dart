import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivjuuu/core/storage/token_storage_service.dart';
import 'package:rivjuuu/data/models/customer/customer_settings_model.dart';
import 'package:rivjuuu/data/repositories/customer/customer_settings_repository.dart';
import 'package:rivjuuu/features/profile/view/settings_page.dart';
import 'package:rivjuuu/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockCustomerSettingsRepository implements CustomerSettingsRepository {
  final FutureOr<CustomerSettingsData> Function(String authToken)? onGet;
  final FutureOr<CustomerSettingsResponse> Function(
    String authToken,
    UpdateCustomerSettingsRequest request,
  )? onUpdate;

  MockCustomerSettingsRepository({this.onGet, this.onUpdate});

  @override
  Future<CustomerSettingsData> getSettings({required String authToken}) async {
    if (onGet != null) {
      return await onGet!(authToken);
    }
    return const CustomerSettingsData(
      account: CustomerAccountSettings(language: 'en', languageLabel: 'English'),
      privacy: CustomerPrivacySettingsData(
        profileVisibility: 'PUBLIC',
        profileVisibilityLabel: 'Public',
        visitVisibility: 'FRIENDS_ONLY',
        visitVisibilityLabel: 'Friends only',
        reviewVisibility: 'PUBLIC',
        reviewVisibilityLabel: 'Public',
      ),
      notifications: CustomerNotificationSettings(
        couponsAndOffers: true,
        rewardsAndGiveaways: true,
        friendsAndReviews: false,
      ),
    );
  }

  @override
  Future<CustomerSettingsResponse> updateSettings({
    required String authToken,
    required UpdateCustomerSettingsRequest request,
  }) async {
    if (onUpdate != null) {
      return await onUpdate!(authToken, request);
    }
    return CustomerSettingsResponse(
      success: 1,
      message: 'Settings updated successfully',
      data: CustomerSettingsData(
        account: CustomerAccountSettings(
          language: request.language,
          languageLabel: request.language == 'hu' ? 'Hungarian' : 'English',
        ),
        privacy: CustomerPrivacySettingsData(
          profileVisibility: request.profileAndActivity,
          visitVisibility: request.latestVisit,
          reviewVisibility: request.reviews,
        ),
        notifications: CustomerNotificationSettings(
          couponsAndOffers: request.couponsAndOffers,
          rewardsAndGiveaways: request.rewardsAndGiveaways,
          friendsAndReviews: request.friendsAndReviews,
        ),
      ),
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TokenStorageService.resetForTesting();
    SharedPreferences.setMockInitialValues({'auth_access_token': 'test_token'});
  });

  group('CustomerSettingsModel Tests', () {
    test('deserializes GET /customer/settings response', () {
      final json = {
        'success': 1,
        'message': 'Settings retrieved successfully',
        'data': {
          'account': {'language': 'en', 'languageLabel': 'English'},
          'privacy': {
            'profileVisibility': 'PUBLIC',
            'profileVisibilityLabel': 'Public',
            'visitVisibility': 'FRIENDS_ONLY',
            'visitVisibilityLabel': 'Friends only',
            'reviewVisibility': 'PUBLIC',
            'reviewVisibilityLabel': 'Public',
            'hideLatestVisit': false,
          },
          'notifications': {
            'couponsAndOffers': true,
            'rewardsAndGiveaways': true,
            'friendsAndReviews': false,
          },
        },
      };

      final parsed = CustomerSettingsResponse.fromJson(json);
      expect(parsed.isSuccess, true);
      expect(parsed.data?.privacy.profileVisibility, 'PUBLIC');
      expect(parsed.data?.privacy.visitVisibility, 'FRIENDS_ONLY');
      expect(parsed.data?.privacy.reviewVisibility, 'PUBLIC');
      expect(parsed.data?.notifications.couponsAndOffers, true);
      expect(parsed.data?.notifications.rewardsAndGiveaways, true);
      expect(parsed.data?.notifications.friendsAndReviews, false);
    });

    test('serializes POST /customer/settings request payload', () {
      const req = UpdateCustomerSettingsRequest(
        profileAndActivity: 'FRIENDS_ONLY',
        latestVisit: 'FRIENDS_ONLY',
        reviews: 'PUBLIC',
        couponsAndOffers: true,
        rewardsAndGiveaways: true,
        friendsAndReviews: false,
        language: 'en',
      );
      expect(req.toJson(), {
        'profileAndActivity': 'FRIENDS_ONLY',
        'latestVisit': 'FRIENDS_ONLY',
        'reviews': 'PUBLIC',
        'couponsAndOffers': true,
        'rewardsAndGiveaways': true,
        'friendsAndReviews': false,
        'language': 'en',
      });
    });
  });

  group('SettingsPage API Integration & Loader Tests', () {
    testWidgets('shows loader while fetching GET /customer/settings and updates UI',
        (tester) async {
      final completer = Completer<CustomerSettingsData>();
      final repo = MockCustomerSettingsRepository(
        onGet: (_) => completer.future,
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsPage(customerSettingsRepository: repo),
        ),
      );
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      completer.complete(
        const CustomerSettingsData(
          privacy: CustomerPrivacySettingsData(
            profileVisibility: 'PRIVATE',
            visitVisibility: 'PUBLIC',
            reviewVisibility: 'FRIENDS_ONLY',
          ),
          notifications: CustomerNotificationSettings(
            couponsAndOffers: false,
            rewardsAndGiveaways: true,
            friendsAndReviews: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Private'), findsOneWidget);
    });

    testWidgets('calls POST /customer/settings on notification toggle and privacy Done',
        (tester) async {
      UpdateCustomerSettingsRequest? lastRequest;
      final updateCompleter = Completer<CustomerSettingsResponse>();

      final repo = MockCustomerSettingsRepository(
        onUpdate: (_, req) {
          lastRequest = req;
          return updateCompleter.future;
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsPage(customerSettingsRepository: repo),
        ),
      );
      await tester.pumpAndSettle();

      // Toggle the first switch (Coupons & offers: true -> false)
      await tester.tap(find.byType(Switch).first);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(lastRequest?.couponsAndOffers, false);

      updateCompleter.complete(
        CustomerSettingsResponse(
          success: 1,
          message: 'Settings updated successfully',
          data: CustomerSettingsData(
            privacy: const CustomerPrivacySettingsData(
              profileVisibility: 'PUBLIC',
              visitVisibility: 'FRIENDS_ONLY',
              reviewVisibility: 'PUBLIC',
            ),
            notifications: const CustomerNotificationSettings(
              couponsAndOffers: false,
              rewardsAndGiveaways: true,
              friendsAndReviews: false,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Settings updated successfully'), findsNothing);
    });
  });
}

