import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivjuuu/core/api/api_exception.dart';
import 'package:rivjuuu/core/routes/app_router.dart';
import 'package:rivjuuu/core/storage/token_storage_service.dart';
import 'package:rivjuuu/data/models/restaurant/restaurant_coupon_api_model.dart';
import 'package:rivjuuu/data/repositories/restaurant/restaurant_coupon_repository.dart';
import 'package:rivjuuu/features/restaurant_coupons/view/restaurant_coupon_form_page.dart';
import 'package:rivjuuu/features/restaurant_coupons/view/restaurant_coupons_page.dart';
import 'package:rivjuuu/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRestaurantCouponRepository implements RestaurantCouponRepository {
  CreateCouponRequest? lastRequest;
  UpdateCouponRequest? lastUpdateRequest;
  String? lastUpdatedCouponId;
  String? lastAuthToken;
  CreateCouponResponse? responseToReturn;
  CouponListResponse? listResponseToReturn;
  ApiException? exceptionToThrow;

  @override
  Future<CreateCouponResponse> createCoupon({
    required String authToken,
    required CreateCouponRequest request,
  }) async {
    lastAuthToken = authToken;
    lastRequest = request;
    if (exceptionToThrow != null) {
      throw exceptionToThrow!;
    }
    return responseToReturn!;
  }

  @override
  Future<CouponListResponse> getCoupons({
    required String authToken,
  }) async {
    lastAuthToken = authToken;
    if (exceptionToThrow != null) {
      throw exceptionToThrow!;
    }
    return listResponseToReturn ??
        const CouponListResponse(
          success: 1,
          message: 'Coupons retrieved successfully',
        );
  }

  @override
  Future<CreateCouponResponse> updateCoupon({
    required String authToken,
    required String couponId,
    required UpdateCouponRequest request,
  }) async {
    lastAuthToken = authToken;
    lastUpdatedCouponId = couponId;
    lastUpdateRequest = request;
    if (exceptionToThrow != null) {
      throw exceptionToThrow!;
    }
    return responseToReturn!;
  }
}

void main() {
  setUp(() {
    TokenStorageService.resetForTesting();
  });

  test('CreateCouponRequest serializes all expected fields', () {
    const request = CreateCouponRequest(
      type: 'BUY_ONE_GET_ONE',
      title: 'Second Margherita free',
      description: 'Buy one get one free',
      giftDescription: 'Margherita Pizza',
      validFrom: '2026-10-01',
      validUntil: '2026-10-31',
      availableDays: ['SAT', 'SUN'],
      startTime: '12:00',
      endTime: '22:00',
      minimumPurchaseHuf: 5000,
      maxUsesPerCustomer: 1,
      maxTotalUses: 100,
      firstTimeOnly: true,
      termsAndConditions: 'Dine-in only',
      pointsAwarded: 40,
      publishAsActive: true,
      locale: 'en',
      translations: [
        CouponTranslationInput(
          locale: 'en',
          title: 'Second Margherita free',
          description: 'Buy one get one free',
          termsAndConditions: 'Dine-in only',
        ),
      ],
    );

    final json = request.toJson();
    expect(json['type'], 'BUY_ONE_GET_ONE');
    expect(json['availableDays'], ['SAT', 'SUN']);
    expect(json['minimumPurchaseHuf'], 5000);
    expect(json['maxUsesPerCustomer'], 1);
    expect(json['maxTotalUses'], 100);
    expect(json['firstTimeOnly'], true);
    expect(json['pointsAwarded'], 40);
    expect(json['publishAsActive'], true);
    expect((json['translations'] as List).length, 1);
  });

  test('CreateCouponResponse parses backend payload cleanly', () {
    final parsed = CreateCouponResponse.fromJson({
      'success': 1,
      'message': 'Coupon created successfully',
      'data': {
        'id': 'coupon-123',
        'restaurantId': 'rest-456',
        'type': 'PERCENTAGE',
        'typeLabel': 'Percentage discount',
        'benefitLabel': '20% OFF',
        'title': '20% off your whole bill',
        'description': 'Get 20% off',
        'termsAndConditions': 'Dine-in only',
        'status': 'ACTIVE',
        'displayStatus': 'Active',
        'tab': 'ACTIVE',
        'discountPercent': 20,
        'fixedDiscountHuf': null,
        'minimumPurchaseHuf': 5000,
        'giftDescription': null,
        'fixedMenuPriceHuf': null,
        'validFrom': '2026-10-01',
        'validUntil': '2026-10-31',
        'availableDays': ['SAT', 'SUN'],
        'startTime': '12:00',
        'endTime': '22:00',
        'maxTotalUses': 100,
        'maxUsesPerCustomer': 1,
        'pointsAwarded': 40,
        'firstTimeOnly': false,
        'redeemedCount': 0,
        'viewsCount': 0,
        'claimsCount': 0,
        'translations': [
          {
            'id': 'tr-1',
            'couponId': 'coupon-123',
            'locale': 'en',
            'title': '20% off your whole bill',
            'description': 'Get 20% off',
            'termsAndConditions': 'Dine-in only',
            'approvalStatus': 'APPROVED',
            'reviewedBy': null,
            'reviewedAt': null,
            'createdAt': '2026-12-11T10:00:00.000Z',
          },
        ],
      },
    });

    expect(parsed.isSuccess, true);
    expect(parsed.data?.id, 'coupon-123');
    expect(parsed.data?.benefitLabel, '20% OFF');
    expect(parsed.data?.availableDays, ['SAT', 'SUN']);
    expect(parsed.data?.translations.first.approvalStatus, 'APPROVED');
  });

  testWidgets('Publish coupon calls createCoupon API and navigates on success', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'auth_access_token': 'test-token-123',
    });

    final fakeRepo = _FakeRestaurantCouponRepository()
      ..responseToReturn = const CreateCouponResponse(
        success: 1,
        message: 'Coupon created successfully',
        data: RestaurantCouponModel(
          id: 'c-1',
          restaurantId: 'r-1',
          type: 'PERCENTAGE',
          typeLabel: 'Percentage discount',
          benefitLabel: '20% OFF',
          title: '20% off your whole bill',
          description: 'Get 20% off the food on your bill when you dine in.',
          termsAndConditions: 'Dine-in only.',
          status: 'ACTIVE',
          displayStatus: 'Active',
          tab: 'ACTIVE',
          discountPercent: 20,
          minimumPurchaseHuf: 5000,
          pointsAwarded: 40,
        ),
      );

    await tester.pumpWidget(
      MaterialApp(
        home: RestaurantCouponFormPage(couponRepository: fakeRepo),
        routes: {
          AppRoutes.restaurantCouponDetail: (_) => const Scaffold(
                body: Center(child: Text('Detail Page')),
              ),
        },
      ),
    );
    await tester.pumpAndSettle();

    // Verify fields are NOT pre-filled
    final textFields = find.byType(TextField);
    expect(
      (tester.widget(textFields.at(0)) as TextField).controller?.text,
      isEmpty,
    );
    expect(
      (tester.widget(textFields.at(2)) as TextField).controller?.text,
      isEmpty,
    );

    // Fill in form fields as a real user would
    await tester.enterText(textFields.at(0), '20% off your whole bill');
    await tester.enterText(textFields.at(2), '20');
    await tester.enterText(textFields.at(3), '5,000');

    await tester.tap(find.text('Publish coupon'));
    await tester.pumpAndSettle();

    expect(fakeRepo.lastAuthToken, 'test-token-123');
    expect(fakeRepo.lastRequest?.type, 'PERCENTAGE');
    expect(fakeRepo.lastRequest?.discountPercent, 20);
    expect(fakeRepo.lastRequest?.minimumPurchaseHuf, 5000);
    expect(find.text('Detail Page'), findsOneWidget);
  });

  testWidgets('Publish coupon shows error snackbar when API fails', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'auth_access_token': 'test-token-123',
    });

    final fakeRepo = _FakeRestaurantCouponRepository()
      ..exceptionToThrow = const ApiException(message: 'Coupon API error');

    await tester.pumpWidget(
      MaterialApp(
        home: RestaurantCouponFormPage(couponRepository: fakeRepo),
        routes: {
          AppRoutes.restaurantCouponDetail: (_) => const Scaffold(
                body: Center(child: Text('Detail Page')),
              ),
        },
      ),
    );
    await tester.pumpAndSettle();

    // Verify fields are NOT pre-filled
    final textFields = find.byType(TextField);
    expect(
      (tester.widget(textFields.at(0)) as TextField).controller?.text,
      isEmpty,
    );
    expect(
      (tester.widget(textFields.at(2)) as TextField).controller?.text,
      isEmpty,
    );

    // Fill in form fields as a real user would
    await tester.enterText(textFields.at(0), '20% off your whole bill');
    await tester.enterText(textFields.at(2), '20');
    await tester.enterText(textFields.at(3), '5,000');

    await tester.tap(find.text('Publish coupon'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump();

    expect(fakeRepo.lastAuthToken, 'test-token-123');
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
    expect(find.text('Coupon API error'), findsOneWidget);
    expect(find.text('Detail Page'), findsNothing);
    expect(find.text('Publish coupon'), findsOneWidget);

    // Advance past the auto-dismiss timer so no pending timers remain.
    await tester.pump(const Duration(seconds: 4));
  });

  testWidgets('Start date and End date pickers update validity dates', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'auth_access_token': 'test-token-123',
    });

    final fakeRepo = _FakeRestaurantCouponRepository()
      ..responseToReturn = const CreateCouponResponse(
        success: 1,
        message: 'Coupon created successfully',
      );

    await tester.pumpWidget(
      MaterialApp(
        home: RestaurantCouponFormPage(couponRepository: fakeRepo),
        routes: {
          AppRoutes.restaurantCouponDetail: (_) => const Scaffold(
                body: Center(child: Text('Detail Page')),
              ),
        },
      ),
    );
    await tester.pumpAndSettle();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final defaultEnd = today.add(const Duration(days: 30));
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    final startLabel = '${today.day} ${months[today.month - 1]} ${today.year}';
    final endLabel =
        '${defaultEnd.day} ${months[defaultEnd.month - 1]} ${defaultEnd.year}';

    await tester.ensureVisible(find.text(startLabel));
    await tester.tap(find.text(startLabel));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text(endLabel));
    await tester.tap(find.text(endLabel));
    await tester.pumpAndSettle();
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    // Verify fields are NOT pre-filled
    final textFields = find.byType(TextField);
    expect(
      (tester.widget(textFields.at(0)) as TextField).controller?.text,
      isEmpty,
    );
    expect(
      (tester.widget(textFields.at(2)) as TextField).controller?.text,
      isEmpty,
    );

    // Fill in form fields as a real user would
    await tester.enterText(textFields.at(0), '20% off your whole bill');
    await tester.enterText(textFields.at(2), '20');
    await tester.enterText(textFields.at(3), '5,000');

    await tester.tap(find.text('Publish coupon'));
    await tester.pumpAndSettle();

    final expectedStart =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final expectedEnd =
        '${defaultEnd.year}-${defaultEnd.month.toString().padLeft(2, '0')}-${defaultEnd.day.toString().padLeft(2, '0')}';
    expect(fakeRepo.lastRequest?.validFrom, expectedStart);
    expect(fakeRepo.lastRequest?.validUntil, expectedEnd);
  });

  test('CouponListResponse parses backend payload cleanly', () {
    final parsed = CouponListResponse.fromJson({
      'success': 1,
      'message': 'Coupons retrieved successfully',
      'data': {
        'coupons': [
          {
            'id': '9a5c9506-c7b0-45f8-8fcd-979c361765fa',
            'restaurantId': 'rest-1',
            'type': 'BUY_ONE_GET_ONE',
            'typeLabel': 'Buy one, get one',
            'benefitLabel': '1+1',
            'title': 'Second Margherita free',
            'description': 'Buy one get one free.',
            'termsAndConditions': 'Weekends only.',
            'status': 'ACTIVE',
            'displayStatus': 'ACTIVE',
            'tab': 'active',
            'discountPercent': null,
            'fixedDiscountHuf': null,
            'minimumPurchaseHuf': 3600,
            'validFrom': '2026-12-10T00:00:00.000Z',
            'validUntil': '2027-01-10T23:59:59.000Z',
            'availableDays': ['SAT', 'SUN'],
            'startTime': '12:00',
            'endTime': '22:00',
            'maxTotalUses': 200,
            'maxUsesPerCustomer': 1,
            'pointsAwarded': 20,
            'firstTimeOnly': false,
            'redeemedCount': 0,
            'viewsCount': 0,
            'claimsCount': 0,
            'translations': [],
          },
        ],
        'counts': {
          'active': 5,
          'scheduled': 0,
          'expiredInactive': 0,
          'total': 5,
        },
        'planSummary': {
          'planName': 'Growth',
          'planCode': 'GROWTH',
          'couponLimit': 10,
          'activeCount': 5,
          'remainingSlots': 5,
        },
      },
    });

    expect(parsed.isSuccess, true);
    expect(parsed.data.coupons.length, 1);
    expect(parsed.data.coupons.first.title, 'Second Margherita free');
    expect(parsed.data.counts.active, 5);
    expect(parsed.data.planSummary.planName, 'Growth');
  });

  testWidgets('RestaurantCouponsContentView renders API coupons without dummy data', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'auth_access_token': 'test-token-123',
    });

    final fakeRepo = _FakeRestaurantCouponRepository()
      ..listResponseToReturn = const CouponListResponse(
        success: 1,
        message: 'Coupons retrieved successfully',
        data: CouponListData(
          coupons: [
            RestaurantCouponModel(
              id: 'c-1',
              restaurantId: 'r-1',
              type: 'BUY_ONE_GET_ONE',
              typeLabel: 'Buy one, get one',
              benefitLabel: '1+1',
              title: 'Real API Coupon',
              description: 'From server',
              termsAndConditions: 'Dine-in only',
              status: 'ACTIVE',
              displayStatus: 'ACTIVE',
              tab: 'active',
              minimumPurchaseHuf: 3600,
              pointsAwarded: 20,
              redeemedCount: 3,
            ),
          ],
          counts: CouponListCounts(
            active: 1,
            scheduled: 0,
            expiredInactive: 0,
            total: 1,
          ),
          planSummary: CouponPlanSummary(
            planName: 'Growth',
            couponLimit: 10,
            activeCount: 1,
          ),
        ),
      );

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RestaurantCouponsContentView(couponRepository: fakeRepo),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(fakeRepo.lastAuthToken, 'test-token-123');
    expect(find.text('Real API Coupon'), findsOneWidget);
    expect(find.text('Active · 1'), findsOneWidget);
    // Ensure hardcoded dummy coupons are gone
    expect(find.text('Free tiramisu with any main'), findsNothing);
    expect(find.text('Aperol spritz for 1,500 HUF'), findsNothing);
  });

  test('UpdateCouponRequest serializes all expected fields', () {
    const request = UpdateCouponRequest(
      title: 'Updated 25% off',
      description: 'Updated desc',
      discountPercent: 25,
      validFrom: '2026-12-10',
      validUntil: '2027-01-31',
      availableDays: ['FRI', 'SAT', 'SUN'],
      startTime: '12:00',
      endTime: '23:00',
      minimumPurchaseHuf: 6000,
      maxUsesPerCustomer: 2,
      maxTotalUses: 150,
      firstTimeOnly: false,
      termsAndConditions: 'Dine-in only.',
      pointsAwarded: 50,
      status: 'ACTIVE',
      locale: 'en',
    );

    final json = request.toJson();
    expect(json['title'], 'Updated 25% off');
    expect(json['discountPercent'], 25);
    expect(json['availableDays'], ['FRI', 'SAT', 'SUN']);
    expect(json['minimumPurchaseHuf'], 6000);
    expect(json['maxUsesPerCustomer'], 2);
    expect(json['maxTotalUses'], 150);
    expect(json['pointsAwarded'], 50);
    expect(json['status'], 'ACTIVE');
    expect(json['locale'], 'en');
  });

  testWidgets('Edit coupon calls updateCoupon API and navigates on success', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      'auth_access_token': 'test-token-123',
    });

    const existing = RestaurantCouponModel(
      id: 'coupon-999',
      restaurantId: 'rest-1',
      type: 'PERCENTAGE',
      typeLabel: 'Percentage discount',
      benefitLabel: '20% OFF',
      title: '20% off bill',
      description: 'Old desc',
      termsAndConditions: 'Old terms',
      status: 'ACTIVE',
      displayStatus: 'ACTIVE',
      tab: 'active',
      discountPercent: 20,
      minimumPurchaseHuf: 5000,
      availableDays: ['FRI', 'SAT', 'SUN'],
      startTime: '12:00',
      endTime: '22:00',
      maxTotalUses: 150,
      maxUsesPerCustomer: 2,
      pointsAwarded: 50,
    );

    final fakeRepo = _FakeRestaurantCouponRepository()
      ..responseToReturn = const CreateCouponResponse(
        success: 1,
        message: 'Coupon updated successfully',
        data: existing,
      );

    await tester.pumpWidget(
      MaterialApp(
        home: RestaurantCouponFormPage(
          couponRepository: fakeRepo,
          existingCoupon: existing,
        ),
        routes: {
          AppRoutes.restaurantCouponDetail: (_) => const Scaffold(
                body: Center(child: Text('Detail Page')),
              ),
          AppRoutes.restaurantCoupons: (_) => const Scaffold(
                body: Center(child: Text('Coupons List Page')),
              ),
        },
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Edit coupon'), findsOneWidget);
    expect(find.text('Save changes'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(0), '25% off bill');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(fakeRepo.lastAuthToken, 'test-token-123');
    expect(fakeRepo.lastUpdatedCouponId, 'coupon-999');
    expect(fakeRepo.lastUpdateRequest?.title, '25% off bill');
    expect(fakeRepo.lastUpdateRequest?.status, 'ACTIVE');
    expect(find.text('Coupons List Page'), findsOneWidget);
  });
}

