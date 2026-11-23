import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivjuuu/core/constants/app_assets.dart';
import 'package:rivjuuu/data/models/restaurant/restaurant_category_model.dart';
import 'package:rivjuuu/data/repositories/category/category_repository.dart';
import 'package:rivjuuu/features/home/bloc/home_bloc.dart';
import 'package:rivjuuu/features/home/view/home_page.dart';
import 'package:rivjuuu/features/home/widgets/home_category_chip_widget.dart';
import 'package:rivjuuu/l10n/app_localizations.dart';

class MockCategoryRepository implements CategoryRepository {
  final List<RestaurantCategoryModel> mockCategories;
  bool shouldThrow;

  MockCategoryRepository({
    this.mockCategories = const [],
    this.shouldThrow = false,
  });

  @override
  Future<List<RestaurantCategoryModel>> getCategories({String? locale}) async {
    if (shouldThrow) {
      throw Exception('Network error');
    }
    return mockCategories;
  }
}

class CallbackMockCategoryRepository implements CategoryRepository {
  final FutureOr<List<RestaurantCategoryModel>> Function() onFetch;

  CallbackMockCategoryRepository({required this.onFetch});

  @override
  Future<List<RestaurantCategoryModel>> getCategories({String? locale}) async {
    return await onFetch();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Category API Response Deserialization Tests', () {
    test('deserializes live /restaurant-category API response structure', () {
      final json = {
        "success": 1,
        "message": "Categories retrieved successfully",
        "data": [
          {
            "id": "f47b6f52-53b3-4a10-a572-dc1687b37315",
            "slug": "italian",
            "name": "Italian",
            "description": "Authentic Italian cuisine",
            "status": "ACTIVE",
            "sortOrder": 1,
            "restaurantsCount": 3,
            "translations": [
              {
                "id": "8c0c6730-a0a0-41fe-9941-7d13333ba29f",
                "categoryId": "f47b6f52-53b3-4a10-a572-dc1687b37315",
                "locale": "en",
                "name": "Italian",
                "description": "Authentic Italian cuisine"
              }
            ],
            "createdAt": "2026-11-17T07:03:27.747Z",
            "updatedAt": "2026-11-20T12:34:12.054Z"
          },
          {
            "id": "b7e2323a-90b3-4781-9642-2bf311a7eaa2",
            "slug": "burger",
            "name": "Burger",
            "description": "Burgers, fries, and street food",
            "status": "ACTIVE",
            "sortOrder": 2,
            "restaurantsCount": 9,
            "translations": [
              {
                "id": "4c05e8cd-5c05-414a-b6df-eff86954d523",
                "categoryId": "b7e2323a-90b3-4781-9642-2bf311a7eaa2",
                "locale": "en",
                "name": "Burger",
                "description": "Burgers, fries, and street food"
              },
              {
                "id": "8509b49e-44c8-4e66-b288-397e5318bb5b",
                "categoryId": "b7e2323a-90b3-4781-9642-2bf311a7eaa2",
                "locale": "hu",
                "name": "Hamburger",
                "description": "Hamburgerek, sült krumpli és street food"
              }
            ],
            "createdAt": "2026-11-16T11:58:00.318Z",
            "updatedAt": "2026-11-16T11:58:00.318Z"
          }
        ],
        "count": 2
      };

      final response = RestaurantCategoriesResponse.fromJson(json);
      expect(response.success, 1);
      expect(response.isSuccess, true);
      expect(response.data.length, 2);
      expect(response.data[0].slug, 'italian');
      expect(response.data[0].name, 'Italian');
      expect(response.data[1].slug, 'burger');
      expect(response.data[1].localizedName('hu'), 'Hamburger');
      expect(response.data[1].localizedName('en'), 'Burger');
      expect(response.data[1].defaultAssetImage, AppAssets.burger);
    });

    test('deserializes user template JSON format with data.categories', () {
      final json = {
        "success": 1,
        "message": "Restaurant details retrieved successfully",
        "data": {
          "id": "rest-1",
          "slug": "italian-bistro",
          "name": "Italian Bistro",
          "categories": [
            {
              "id": "cat-1",
              "slug": "italian",
              "name": "Italian"
            },
            {
              "id": "cat-2",
              "slug": "burger",
              "name": "Burger"
            }
          ]
        }
      };

      final response = RestaurantCategoriesResponse.fromJson(json);
      expect(response.success, 1);
      expect(response.data.length, 2);
      expect(response.data[0].id, 'cat-1');
      expect(response.data[0].name, 'Italian');
      expect(response.data[1].name, 'Burger');
    });
  });

  group('HomeBloc Live Categories Integration Tests', () {
    test('fetches live categories and replaces mock data', () async {
      final mockRepo = MockCategoryRepository(
        mockCategories: const [
          RestaurantCategoryModel(
            id: 'live-1',
            slug: 'italian',
            name: 'Italian',
            description: 'Authentic Italian cuisine',
          ),
          RestaurantCategoryModel(
            id: 'live-2',
            slug: 'burger',
            name: 'Burger',
            description: 'Delicious burgers',
          ),
        ],
      );

      final bloc = HomeBloc(categoryRepository: mockRepo);

      // Wait for async load to finish
      await Future.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.categories.length, 2);
      expect(bloc.state.categories[0].title, 'Italian');
      expect(bloc.state.categories[0].imagePath, AppAssets.pasta);
      expect(bloc.state.categories[1].title, 'Burger');
      expect(bloc.state.categories[1].imagePath, AppAssets.burger);
      expect(bloc.state.isCategoriesLoading, false);

      // Verify that mock dummy data (Pizza, Desserts, Café) is completely gone
      final titles = bloc.state.categories.map((c) => c.title).toList();
      expect(titles.contains('Pizza'), false);
      expect(titles.contains('Desserts'), false);

      await bloc.close();
    });

    test('handles category fetch error gracefully without crash', () async {
      final mockRepo = MockCategoryRepository(shouldThrow: true);
      final bloc = HomeBloc(categoryRepository: mockRepo);

      await Future.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.isCategoriesLoading, false);
      expect(bloc.state.categoriesError, isNotNull);
      expect(bloc.state.categories, isEmpty);

      await bloc.close();
    });
  });

  group('HomePage & HomeCategoryChipWidget UI Tests', () {
    testWidgets('shows CircularProgressIndicator while HomePage loads and replaces it upon completion', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final completer = Completer<List<RestaurantCategoryModel>>();
      final mockRepo = CallbackMockCategoryRepository(
        onFetch: () => completer.future,
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: HomePage(categoryRepository: mockRepo),
        ),
      );

      // Initially while loading, CircularProgressIndicator must be displayed
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Categories'), findsNothing);

      // Complete the categories API
      completer.complete(const [
        RestaurantCategoryModel(
          id: 'cat-async',
          slug: 'italian',
          name: 'Italian',
        ),
      ]);

      await tester.pumpAndSettle();

      // CircularProgressIndicator is removed, home screen content is rendered
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.widgetWithText(HomeCategoryChipWidget, 'Italian'), findsOneWidget);
    });

    testWidgets('renders live categories on customer home dashboard', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final mockRepo = MockCategoryRepository(
        mockCategories: const [
          RestaurantCategoryModel(
            id: 'cat-1',
            slug: 'italian',
            name: 'Italian',
          ),
          RestaurantCategoryModel(
            id: 'cat-2',
            slug: 'burger',
            name: 'Burger',
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: HomePage(categoryRepository: mockRepo),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Categories'), findsOneWidget);
      expect(find.widgetWithText(HomeCategoryChipWidget, 'Italian'), findsOneWidget);
      expect(find.widgetWithText(HomeCategoryChipWidget, 'Burger'), findsOneWidget);
      // Dummy categories like 'Café' should NOT be present
      expect(find.widgetWithText(HomeCategoryChipWidget, 'Café'), findsNothing);
    });

    testWidgets('renders Hungarian localized category names on customer home dashboard', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final mockRepo = MockCategoryRepository(
        mockCategories: const [
          RestaurantCategoryModel(
            id: 'cat-1',
            slug: 'italian',
            name: 'Italian',
            translations: [
              CategoryTranslation(locale: 'hu', name: 'Olasz'),
              CategoryTranslation(locale: 'en', name: 'Italian'),
            ],
          ),
          RestaurantCategoryModel(
            id: 'cat-2',
            slug: 'burger',
            name: 'Burger',
            translations: [
              CategoryTranslation(locale: 'hu', name: 'Hamburger'),
              CategoryTranslation(locale: 'en', name: 'Burger'),
            ],
          ),
        ],
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('hu'),
          home: HomePage(categoryRepository: mockRepo),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.widgetWithText(HomeCategoryChipWidget, 'Olasz'), findsOneWidget);
      expect(find.widgetWithText(HomeCategoryChipWidget, 'Hamburger'), findsOneWidget);
    });

    testWidgets('Pull to refresh on HomePage triggers refresh and reloads categories', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      int callCount = 0;
      final mockRepo = CallbackMockCategoryRepository(
        onFetch: () {
          callCount++;
          if (callCount == 1) {
            return const [
              RestaurantCategoryModel(
                id: 'cat-1',
                slug: 'italian',
                name: 'Italian',
              ),
            ];
          } else {
            return const [
              RestaurantCategoryModel(
                id: 'cat-1',
                slug: 'italian',
                name: 'Italian',
              ),
              RestaurantCategoryModel(
                id: 'cat-2',
                slug: 'burger',
                name: 'Burger',
              ),
            ];
          }
        },
      );

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: HomePage(categoryRepository: mockRepo),
        ),
      );

      await tester.pumpAndSettle();

      // Initially only Italian was loaded
      expect(find.byType(RefreshIndicator), findsOneWidget);
      expect(find.widgetWithText(HomeCategoryChipWidget, 'Italian'), findsOneWidget);
      expect(find.widgetWithText(HomeCategoryChipWidget, 'Burger'), findsNothing);

      // Perform pull-to-refresh gesture
      await tester.fling(find.byType(SingleChildScrollView), const Offset(0, 300), 1000);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      // After pull-to-refresh, callCount > 1 and both categories are visible
      expect(callCount >= 2, true);
      expect(find.widgetWithText(HomeCategoryChipWidget, 'Italian'), findsOneWidget);
      expect(find.widgetWithText(HomeCategoryChipWidget, 'Burger'), findsOneWidget);
    });
  });
}
