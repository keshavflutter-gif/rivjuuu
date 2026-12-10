import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivjuuu/core/storage/token_storage_service.dart';
import 'package:rivjuuu/data/models/common/static_page_api_model.dart';
import 'package:rivjuuu/data/models/customer/customer_settings_model.dart';
import 'package:rivjuuu/data/repositories/common/static_page_repository.dart';
import 'package:rivjuuu/data/repositories/customer/customer_settings_repository.dart';
import 'package:rivjuuu/features/language/bloc/language_bloc.dart';
import 'package:rivjuuu/features/profile/view/settings_page.dart';
import 'package:rivjuuu/features/profile/view/static_page_view.dart';
import 'package:rivjuuu/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockStaticPageRepository implements StaticPageRepository {
  final FutureOr<StaticPageListResponse> Function()? onGetList;
  final FutureOr<StaticPageDetailResponse> Function(String id)? onGetDetail;

  MockStaticPageRepository({this.onGetList, this.onGetDetail});

  @override
  Future<StaticPageListResponse> getStaticPages({String? authToken}) async {
    if (onGetList != null) return await onGetList!();
    return const StaticPageListResponse(
      success: true,
      message: 'Static pages retrieved successfully',
      count: 3,
      data: [
        StaticPageData(
          id: '66c32ab8-c08a-438f-966a-240df44dfff7',
          key: 'help-contact-support',
          type: 'HELP_SUPPORT',
          pageTitle: 'Help & contact support',
          description: 'Need help with your Rivju account?',
          phone: '+0123456789',
          email: 'support@gmail.com',
          location: 'Budapest, Hungary',
        ),
        StaticPageData(
          id: 'f0920f7d-6abf-4cef-bc16-fdad926e88de',
          key: 'privacy-policy',
          type: 'PRIVACY_POLICY',
          pageTitle: 'Privacy Policy',
          description: 'This Privacy Policy describes how Rivju collects data.',
          version: '1.0',
        ),
        StaticPageData(
          id: 'a98e685d-e24a-4a56-a823-df6c68108b8a',
          key: 'terms-and-conditions',
          type: 'TERMS_CONDITIONS',
          pageTitle: 'Terms and Conditions',
          description: 'By accessing Rivju, you agree to these terms.',
          version: '1.0',
        ),
      ],
    );
  }

  @override
  Future<StaticPageDetailResponse> getStaticPageDetail({
    required String id,
    String? authToken,
  }) async {
    if (onGetDetail != null) return await onGetDetail!(id);
    final list = await getStaticPages(authToken: authToken);
    final match = list.data.firstWhere(
      (e) => e.id == id,
      orElse: () => list.data.first,
    );
    return StaticPageDetailResponse(
      success: true,
      message: 'Static Data Found',
      data: match,
    );
  }
}

class _StubCustomerSettingsRepository implements CustomerSettingsRepository {
  @override
  Future<CustomerSettingsData> getSettings({required String authToken}) async {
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
    final data = await getSettings(authToken: authToken);
    return CustomerSettingsResponse(
      success: 1,
      message: 'Settings updated',
      data: data,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TokenStorageService.resetForTesting();
    SharedPreferences.setMockInitialValues({'auth_access_token': 'test_token'});
  });

  test('StaticPageListResponse and StaticPageDetailResponse deserialize properly',
      () {
    final listJson = {
      'success': true,
      'message': 'Static pages retrieved successfully',
      'count': 3,
      'data': [
        {
          'id': '66c32ab8-c08a-438f-966a-240df44dfff7',
          'key': 'help-contact-support',
          'type': 'HELP_SUPPORT',
          'pageTitle': 'Help & contact support',
          'description': 'Support description',
          'phone': '+0123456789',
          'email': 'support@gmail.com',
          'location': 'Budapest',
          'translations': [
            {
              'locale': 'en',
              'pageTitle': 'Help & contact support',
              'description': 'Support description',
            },
            {
              'locale': 'hu',
              'pageTitle': 'Súgó és kapcsolat',
              'description': 'Segítség',
            },
          ],
        },
      ],
    };

    final listParsed = StaticPageListResponse.fromJson(listJson);
    expect(listParsed.isSuccess, isTrue);
    expect(listParsed.count, 3);
    expect(listParsed.data.first.localizedTitle('hu'), 'Súgó és kapcsolat');
    expect(listParsed.data.first.localizedDescription('hu'), 'Segítség');

    final detailJson = {
      'success': 1,
      'message': 'Static Data Found',
      'data': listJson['data'] is List ? (listJson['data'] as List).first : null,
    };

    final detailParsed = StaticPageDetailResponse.fromJson(detailJson);
    expect(detailParsed.isSuccess, isTrue);
    expect(detailParsed.data?.email, 'support@gmail.com');
    expect(detailParsed.data?.phone, '+0123456789');
  });

  testWidgets(
      'StaticPageView fetches GET /staticpage and GET /staticpage/{id} with loader',
      (tester) async {
    final listCompleter = Completer<StaticPageListResponse>();
    final detailCompleter = Completer<StaticPageDetailResponse>();
    String? requestedDetailId;

    final repo = MockStaticPageRepository(
      onGetList: () => listCompleter.future,
      onGetDetail: (id) {
        requestedDetailId = id;
        return detailCompleter.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: StaticPageView(
          pageType: 'HELP_SUPPORT',
          fallbackTitle: 'Help & contact support',
          staticPageRepository: repo,
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    listCompleter.complete(
      const StaticPageListResponse(
        success: true,
        message: 'Static pages retrieved successfully',
        data: [
          StaticPageData(
            id: '66c32ab8-c08a-438f-966a-240df44dfff7',
            type: 'HELP_SUPPORT',
            pageTitle: 'Help & contact support',
          ),
        ],
      ),
    );
    await tester.pump();

    detailCompleter.complete(
      const StaticPageDetailResponse(
        success: true,
        message: 'Static Data Found',
        data: StaticPageData(
          id: '66c32ab8-c08a-438f-966a-240df44dfff7',
          type: 'HELP_SUPPORT',
          pageTitle: 'Help & contact support',
          description: 'Need help with your Rivju account?',
          email: 'support@gmail.com',
          phone: '+0123456789',
          location: 'Budapest',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(requestedDetailId, '66c32ab8-c08a-438f-966a-240df44dfff7');
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Need help with your Rivju account?'), findsOneWidget);
    expect(find.text('support@gmail.com'), findsOneWidget);
    expect(find.text('+0123456789'), findsOneWidget);
    expect(find.text('Budapest'), findsOneWidget);
  });

  testWidgets(
      'Customer SettingsPage opens Privacy Policy via StaticPageView',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    String? requestedDetailId;
    final staticRepo = MockStaticPageRepository(
      onGetDetail: (id) {
        requestedDetailId = id;
        return const StaticPageDetailResponse(
          success: true,
          message: 'Static Data Found',
          data: StaticPageData(
            id: 'f0920f7d-6abf-4cef-bc16-fdad926e88de',
            type: 'PRIVACY_POLICY',
            pageTitle: 'Privacy Policy',
            description:
                'This Privacy Policy describes how Rivju collects data.',
            version: '1.0',
          ),
        );
      },
    );

    await tester.pumpWidget(
      BlocProvider(
        create: (_) => LanguageBloc(),
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SettingsPage(
            customerSettingsRepository: _StubCustomerSettingsRepository(),
            staticPageRepository: staticRepo,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Privacy Policy'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();

    expect(requestedDetailId, 'f0920f7d-6abf-4cef-bc16-fdad926e88de');
    expect(
      find.text('This Privacy Policy describes how Rivju collects data.'),
      findsOneWidget,
    );
    expect(find.text('Version 1.0'), findsOneWidget);
  });
}

