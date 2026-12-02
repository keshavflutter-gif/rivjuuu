import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivjuuu/core/storage/token_storage_service.dart';
import 'package:rivjuuu/data/models/restaurant/restaurant_settings_model.dart';
import 'package:rivjuuu/data/repositories/restaurant/restaurant_settings_repository.dart';
import 'package:rivjuuu/features/restaurant_profile/view/restaurant_settings_page.dart';
import 'package:rivjuuu/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockRestaurantSettingsRepository implements RestaurantSettingsRepository {
  final FutureOr<RestaurantSettingsResponse> Function(
    String authToken,
    UpdateRestaurantSettingsRequest request,
  )? onUpdate;

  MockRestaurantSettingsRepository({this.onUpdate});

  @override
  Future<RestaurantSettingsResponse> updateSettings({
    required String authToken,
    required UpdateRestaurantSettingsRequest request,
  }) async {
    if (onUpdate != null) {
      return await onUpdate!(authToken, request);
    }
    return RestaurantSettingsResponse(
      success: 1,
      message: 'Restaurant settings updated successfully',
      data: RestaurantSettingsData(
        restaurantId: 'r-1',
        language: request.language,
        couponRedemptions: request.couponRedemptions,
        giveawayUpdates: request.giveawayUpdates,
        loyaltyRewards: request.loyaltyRewards,
        subscriptionBilling: request.subscriptionBilling,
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

  group('RestaurantSettingsModel Tests', () {
    test('deserializes POST /restaurant/settings response', () {
      final json = {
        'success': 1,
        'message': 'Restaurant settings updated successfully',
        'data': {
          'restaurantId': 'abd0bd3a-4660-4ed7-9957-28c1f5cb9315',
          'restaurantName': 'Trattoria Nonna Rosa',
          'restaurantSlug': 'trattoria-nonna-rosa',
          'account': {'language': 'en', 'languageLabel': 'English'},
          'notifications': {
            'couponRedemptions': false,
            'giveawayUpdates': true,
            'loyaltyRewards': true,
            'subscriptionBilling': true,
          },
          'couponRedemptions': false,
          'giveawayUpdates': true,
          'loyaltyRewards': true,
          'subscriptionBilling': true,
          'language': 'en',
          'languageLabel': 'English',
        },
      };

      final parsed = RestaurantSettingsResponse.fromJson(json);
      expect(parsed.isSuccess, true);
      expect(parsed.data?.couponRedemptions, false);
      expect(parsed.data?.giveawayUpdates, true);
      expect(parsed.data?.loyaltyRewards, true);
      expect(parsed.data?.subscriptionBilling, true);
      expect(parsed.data?.language, 'en');
    });

    test('serializes POST /restaurant/settings request payload', () {
      const req = UpdateRestaurantSettingsRequest(
        language: 'en',
        couponRedemptions: false,
        giveawayUpdates: true,
        loyaltyRewards: true,
        subscriptionBilling: true,
      );
      expect(req.toJson(), {
        'language': 'en',
        'couponRedemptions': false,
        'giveawayUpdates': true,
        'loyaltyRewards': true,
        'subscriptionBilling': true,
      });
    });
  });

  group('RestaurantSettingsPage API & Loader Tests', () {
    testWidgets(
        'shows loader while updating notification switch and shows no snackbar',
        (tester) async {
      UpdateRestaurantSettingsRequest? lastRequest;
      final completer = Completer<RestaurantSettingsResponse>();
      final repo = MockRestaurantSettingsRepository(
        onUpdate: (_, req) {
          lastRequest = req;
          return completer.future;
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RestaurantSettingsPage(restaurantSettingsRepository: repo),
        ),
      );
      await tester.pumpAndSettle();

      // Tap the first switch (Coupon redemptions: true -> false)
      await tester.tap(find.text('Coupon redemptions'));
      // Note: tap the switch itself by finding AnimatedContainer inside _buildSwitchRow
      await tester.tap(find.byType(AnimatedContainer).first);
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(lastRequest?.couponRedemptions, false);

      completer.complete(
        const RestaurantSettingsResponse(
          success: 1,
          message: 'Restaurant settings updated successfully',
          data: RestaurantSettingsData(
            language: 'en',
            couponRedemptions: false,
            giveawayUpdates: true,
            loyaltyRewards: false,
            subscriptionBilling: true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Restaurant settings updated successfully'), findsNothing);
    });
  });
}

