import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivjuuu/core/routes/app_router.dart';
import 'package:rivjuuu/core/storage/token_storage_service.dart';
import 'package:rivjuuu/data/models/restaurant/menu_asset_api_model.dart';
import 'package:rivjuuu/data/models/restaurant/menu_category_api_model.dart';
import 'package:rivjuuu/data/models/restaurant/menu_item_api_model.dart';
import 'package:rivjuuu/data/repositories/restaurant/menu_asset_repository.dart';
import 'package:rivjuuu/data/repositories/restaurant/menu_category_repository.dart';
import 'package:rivjuuu/data/repositories/restaurant/menu_item_repository.dart';
import 'package:rivjuuu/features/restaurant_profile/view/restaurant_menu_categories_page.dart';
import 'package:rivjuuu/features/restaurant_profile/view/restaurant_menu_manage_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockMenuCategoryRepository implements MenuCategoryRepository {
  final FutureOr<CreateMenuSectionResponse> Function(
    String authToken,
    CreateMenuSectionRequest request,
  )? onCreate;

  final FutureOr<CreateMenuSectionResponse> Function(
    String authToken,
    String sectionId,
    CreateMenuSectionRequest request,
  )? onUpdate;

  final FutureOr<MenuSectionListResponse> Function(String authToken)? onGetList;

  final FutureOr<DeleteMenuSectionResponse> Function(
    String authToken,
    String sectionId,
  )? onDelete;

  MockMenuCategoryRepository({
    this.onCreate,
    this.onUpdate,
    this.onGetList,
    this.onDelete,
  });

  @override
  Future<CreateMenuSectionResponse> createMenuSection({
    required String authToken,
    required CreateMenuSectionRequest request,
  }) async {
    if (onCreate != null) {
      return await onCreate!(authToken, request);
    }
    return CreateMenuSectionResponse(
      success: 1,
      message: 'Menu section created successfully',
      data: MenuSectionData(
        id: 'cae726e3-7cfa-4f23-a54f-98437dd49570',
        name: request.sectionName,
        description: request.description,
      ),
    );
  }

  @override
  Future<CreateMenuSectionResponse> updateMenuSection({
    required String authToken,
    required String sectionId,
    required CreateMenuSectionRequest request,
  }) async {
    if (onUpdate != null) {
      return await onUpdate!(authToken, sectionId, request);
    }
    return CreateMenuSectionResponse(
      success: 1,
      message: 'Menu section updated successfully',
      data: MenuSectionData(
        id: sectionId,
        name: request.sectionName,
        description: request.description,
      ),
    );
  }

  @override
  Future<MenuSectionListResponse> getMenuSections({
    required String authToken,
  }) async {
    if (onGetList != null) {
      return await onGetList!(authToken);
    }
    return const MenuSectionListResponse(
      success: 1,
      message: 'Menu sections retrieved successfully',
      data: [],
    );
  }

  @override
  Future<DeleteMenuSectionResponse> deleteMenuSection({
    required String authToken,
    required String sectionId,
  }) async {
    if (onDelete != null) {
      return await onDelete!(authToken, sectionId);
    }
    return DeleteMenuSectionResponse(
      success: 1,
      message: 'Menu section and its items deleted successfully',
      deletedId: sectionId,
    );
  }
}

class MockMenuItemRepository implements MenuItemRepository {
  final FutureOr<CreateMenuItemResponse> Function(
    String authToken,
    CreateMenuItemRequest request,
  )? onCreate;

  final FutureOr<CreateMenuItemResponse> Function(
    String authToken,
    String itemId,
    CreateMenuItemRequest request,
  )? onUpdate;

  final FutureOr<MenuItemListResponse> Function(String authToken)? onGetList;

  final FutureOr<DeleteMenuItemResponse> Function(
    String authToken,
    String itemId,
  )? onDelete;

  final FutureOr<CreateMenuItemResponse> Function(
    String authToken,
    String itemId,
  )? onToggleSoldOut;

  MockMenuItemRepository({
    this.onCreate,
    this.onUpdate,
    this.onGetList,
    this.onDelete,
    this.onToggleSoldOut,
  });

  @override
  Future<CreateMenuItemResponse> createMenuItem({
    required String authToken,
    required CreateMenuItemRequest request,
  }) async {
    if (onCreate != null) {
      return await onCreate!(authToken, request);
    }
    return CreateMenuItemResponse(
      success: 1,
      message: 'Menu item created successfully',
      data: MenuItemData(
        id: 'item-1',
        categoryId: request.categoryId,
        name: request.itemName,
        description: request.description,
        price: request.price,
      ),
    );
  }

  @override
  Future<CreateMenuItemResponse> updateMenuItem({
    required String authToken,
    required String itemId,
    required CreateMenuItemRequest request,
  }) async {
    if (onUpdate != null) {
      return await onUpdate!(authToken, itemId, request);
    }
    return CreateMenuItemResponse(
      success: 1,
      message: 'Menu item updated successfully',
      data: MenuItemData(
        id: itemId,
        categoryId: request.categoryId,
        name: request.itemName,
        description: request.description,
        price: request.price,
        formattedPrice: '${request.price} HUF',
      ),
    );
  }

  @override
  Future<MenuItemListResponse> getMenuItems({
    required String authToken,
  }) async {
    if (onGetList != null) {
      return await onGetList!(authToken);
    }
    return const MenuItemListResponse(
      success: 1,
      message: 'Restaurant menu retrieved successfully',
      items: [],
    );
  }

  @override
  Future<DeleteMenuItemResponse> deleteMenuItem({
    required String authToken,
    required String itemId,
  }) async {
    if (onDelete != null) {
      return await onDelete!(authToken, itemId);
    }
    return DeleteMenuItemResponse(
      success: 1,
      message: 'Menu item deleted successfully',
      deletedId: itemId,
    );
  }

  @override
  Future<CreateMenuItemResponse> toggleMenuItemSoldOut({
    required String authToken,
    required String itemId,
  }) async {
    if (onToggleSoldOut != null) {
      return await onToggleSoldOut!(authToken, itemId);
    }
    return CreateMenuItemResponse(
      success: 1,
      message: 'Menu item marked as sold out',
      data: MenuItemData(
        id: itemId,
        isAvailable: false,
        isSoldOut: true,
      ),
    );
  }
}

class MockMenuAssetRepository implements MenuAssetRepository {
  final FutureOr<UploadMenuAssetResponse> Function(
    String authToken,
    String filePath,
  )? onUpload;

  final FutureOr<UploadMenuAssetResponse> Function(
    String authToken,
    String assetId,
    String filePath,
  )? onUpdate;

  final FutureOr<DeleteMenuAssetResponse> Function(
    String authToken,
    String assetId,
  )? onDelete;

  final FutureOr<MenuAssetListResponse> Function(String authToken)? onGetList;

  MockMenuAssetRepository({
    this.onUpload,
    this.onUpdate,
    this.onDelete,
    this.onGetList,
  });

  @override
  Future<UploadMenuAssetResponse> uploadMenuAsset({
    required String authToken,
    required String filePath,
  }) async {
    if (onUpload != null) {
      return await onUpload!(authToken, filePath);
    }
    return const UploadMenuAssetResponse(
      success: 1,
      message: '1 menu asset(s) uploaded successfully',
      data: MenuAssetData(
        id: '8740f4c9-7014-4cf5-901c-735d04252e1a',
        title: 'tiramisu',
        fileType: 'IMAGE',
      ),
    );
  }

  @override
  Future<UploadMenuAssetResponse> updateMenuAsset({
    required String authToken,
    required String assetId,
    required String filePath,
  }) async {
    if (onUpdate != null) {
      return await onUpdate!(authToken, assetId, filePath);
    }
    return UploadMenuAssetResponse(
      success: 1,
      message: 'Menu asset updated successfully',
      data: MenuAssetData(
        id: assetId,
        title: 'tiramisu',
        fileType: 'IMAGE',
      ),
    );
  }

  @override
  Future<DeleteMenuAssetResponse> deleteMenuAsset({
    required String authToken,
    required String assetId,
  }) async {
    if (onDelete != null) {
      return await onDelete!(authToken, assetId);
    }
    return DeleteMenuAssetResponse(
      success: 1,
      message: 'Menu asset deleted successfully',
      deletedId: assetId,
    );
  }

  @override
  Future<MenuAssetListResponse> getMenuAssets({
    required String authToken,
  }) async {
    if (onGetList != null) {
      return await onGetList!(authToken);
    }
    return const MenuAssetListResponse(
      success: 1,
      message: 'Menu assets retrieved successfully',
      data: [],
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    TokenStorageService.resetForTesting();
    SharedPreferences.setMockInitialValues({'auth_access_token': 'test_token'});
  });

  test('CreateMenuSectionModel serializes request and deserializes response',
      () {
    const req = CreateMenuSectionRequest(
      sectionName: 'Desserts',
      description: 'Desserts',
    );
    expect(req.toJson(), {'sectionName': 'Desserts', 'description': 'Desserts'});

    final res = CreateMenuSectionResponse.fromJson({
      'success': 1,
      'message': 'Menu section created successfully',
      'data': {
        'id': 'cae726e3-7cfa-4f23-a54f-98437dd49570',
        'restaurantId': 'abd0bd3a-4660-4ed7-9957-28c1f5cb9315',
        'name': 'Desserts',
        'description': 'Desserts',
        'sortOrder': 0,
        'status': 'ACTIVE',
        'itemsCount': 0,
      },
    });
    expect(res.isSuccess, isTrue);
    expect(res.data?.id, 'cae726e3-7cfa-4f23-a54f-98437dd49570');
    expect(res.data?.name, 'Desserts');
  });

  testWidgets(
      'RestaurantMenuCategoriesPage shows Add category placeholder when empty and calls POST /menu/sections with loader',
      (tester) async {
    final completer = Completer<CreateMenuSectionResponse>();
    CreateMenuSectionRequest? captured;
    final repo = MockMenuCategoryRepository(
      onCreate: (_, req) {
        captured = req;
        return completer.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        home: RestaurantMenuCategoriesPage(
          menuCategoryRepository: repo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No menu categories yet'), findsOneWidget);
    expect(find.text('Add category'), findsOneWidget);

    await tester.tap(find.text('Add category'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Appetizers, Starters, Wines'),
      'Desserts',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Desserts, Sweet treats'),
      'Sweet Desserts',
    );
    await tester.tap(find.text('Create category'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(captured?.sectionName, 'Desserts');
    expect(captured?.description, 'Sweet Desserts');

    completer.complete(
      const CreateMenuSectionResponse(
        success: 1,
        message: 'Menu section created successfully',
        data: MenuSectionData(
          id: 'sec-1',
          name: 'Desserts',
          description: 'Sweet Desserts',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Desserts'), findsOneWidget);
    expect(find.text('Menu section created successfully'), findsWidgets);
  });

  testWidgets(
      'RestaurantMenuManagePage switches cleanly between 3 separate views: Categories, Menu items, Photos & PDF',
      (tester) async {
    TokenStorageService.resetForTesting();
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: MockMenuCategoryRepository(),
          menuItemRepository: MockMenuItemRepository(),
          menuAssetRepository: MockMenuAssetRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tab 0 (Categories) is selected by default with empty placeholder (no dummy categories)
    expect(find.text('No menu categories yet'), findsOneWidget);

    // Switch to Tab 1 (Menu items)
    await tester.tap(find.text('Menu items'));
    await tester.pumpAndSettle();
    expect(find.text('No menu categories yet').hitTestable(), findsNothing);

    // Switch to Tab 2 (Photos & PDF)
    await tester.tap(find.text('Photos & PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Upload menu photos or PDF'), findsOneWidget);
  });

  test('MenuSectionListResponse deserializes category list response', () {
    final json = {
      'success': 1,
      'message': 'Menu sections retrieved successfully',
      'data': [
        {
          'id': '04e49671-f201-4e7b-be61-35961520392f',
          'restaurantId': 'd8370437-f1ed-45d7-a28a-8115218cf939',
          'name': 'Pizza',
          'description': 'Delisious pizza',
          'sortOrder': 0,
          'status': 'ACTIVE',
          'itemsCount': 0,
        },
        {
          'id': '2f6415dd-a82c-409b-9ff2-304917e9501d',
          'restaurantId': 'd8370437-f1ed-45d7-a28a-8115218cf939',
          'name': 'Burgers',
          'description': 'Delisious Burgers',
          'sortOrder': 1,
          'status': 'ACTIVE',
          'itemsCount': 2,
        },
      ],
    };

    final parsed = MenuSectionListResponse.fromJson(json);
    expect(parsed.isSuccess, isTrue);
    expect(parsed.data.length, 2);
    expect(parsed.data[0].name, 'Pizza');
    expect(parsed.data[1].name, 'Burgers');
    expect(parsed.data[1].itemsCount, 2);
  });

  testWidgets(
      'RestaurantMenuManagePage loads categories via GET /menu/sections with loader',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final completer = Completer<MenuSectionListResponse>();
    String? capturedToken;

    final mockRepo = MockMenuCategoryRepository(
      onGetList: (token) {
        capturedToken = token;
        return completer.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: mockRepo,
          menuItemRepository: MockMenuItemRepository(),
          menuAssetRepository: MockMenuAssetRepository(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Loader is visible while fetching categories
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(
      const MenuSectionListResponse(
        success: 1,
        message: 'Menu sections retrieved successfully',
        data: [
          MenuSectionData(
            id: '04e49671-f201-4e7b-be61-35961520392f',
            name: 'Pizza',
            sortOrder: 0,
            itemsCount: 0,
          ),
          MenuSectionData(
            id: '2f6415dd-a82c-409b-9ff2-304917e9501d',
            name: 'Burgers',
            sortOrder: 1,
            itemsCount: 3,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedToken, 'test_token');
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Pizza'), findsOneWidget);
    expect(find.text('Burgers'), findsOneWidget);
    expect(find.text('3 items'), findsOneWidget);
  });

  test('CreateMenuItemResponse deserializes server response', () {
    final json = {
      'success': 1,
      'message': 'Menu item created successfully',
      'data': {
        'id': 'item-123',
        'categoryId': '04e49671-f201-4e7b-be61-35961520392f',
        'name': '7 Cheese pizza',
        'description': 'Cold Coffee',
        'price': 100,
        'status': 'ACTIVE',
      },
    };

    final parsed = CreateMenuItemResponse.fromJson(json);
    expect(parsed.isSuccess, isTrue);
    expect(parsed.data?.name, '7 Cheese pizza');
    expect(parsed.data?.price, '100');
    expect(
      parsed.data?.categoryId,
      '04e49671-f201-4e7b-be61-35961520392f',
    );
  });

  testWidgets(
      'RestaurantMenuManagePage shows Add item placeholder when empty and calls POST /menu/items with loader',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final completer = Completer<CreateMenuItemResponse>();
    String? capturedToken;
    CreateMenuItemRequest? capturedRequest;

    final mockCategoryRepo = MockMenuCategoryRepository(
      onGetList: (_) => const MenuSectionListResponse(
        success: 1,
        message: 'Menu sections retrieved successfully',
        data: [
          MenuSectionData(
            id: '04e49671-f201-4e7b-be61-35961520392f',
            name: 'Pizza',
            sortOrder: 0,
            itemsCount: 0,
          ),
        ],
      ),
    );

    final mockItemRepo = MockMenuItemRepository(
      onCreate: (token, req) {
        capturedToken = token;
        capturedRequest = req;
        return completer.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: mockCategoryRepo,
          menuItemRepository: mockItemRepo,
          menuAssetRepository: MockMenuAssetRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Menu items tab
    await tester.tap(find.text('Menu items'));
    await tester.pumpAndSettle();

    // Empty placeholder for menu items should be shown
    expect(find.text('No menu items yet'), findsOneWidget);
    expect(find.text('Add item'), findsOneWidget);

    // Tap Add item button
    await tester.tap(find.text('Add item'));
    await tester.pumpAndSettle();

    // Default dropdown hint should be 'Select Category'
    expect(find.text('Select Category'), findsOneWidget);
    await tester.tap(find.text('Select Category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pizza').last);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Cacio e pepe'),
      '7 Cheese pizza',
    );
    await tester.enterText(
      find.widgetWithText(
        TextField,
        'e.g. Tonnarelli, pecorino romano, black pepper',
      ),
      'Extra cheesy',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. 3,900'),
      '100',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Add item').last);
    await tester.pump();

    // Loader visible while API is in flight
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(
      const CreateMenuItemResponse(
        success: 1,
        message: 'Menu item created successfully',
        data: MenuItemData(
          id: 'item-1',
          categoryId: '04e49671-f201-4e7b-be61-35961520392f',
          name: '7 Cheese pizza',
          description: 'Extra cheesy',
          price: '100',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedToken, 'test_token');
    expect(capturedRequest?.itemName, '7 Cheese pizza');
    expect(capturedRequest?.price, '100');
    expect(capturedRequest?.description, 'Extra cheesy');
    expect(
      capturedRequest?.categoryId,
      '04e49671-f201-4e7b-be61-35961520392f',
    );
    expect(find.text('7 Cheese pizza'), findsOneWidget);
    expect(find.text('No menu items yet'), findsNothing);
  });

  test('MenuItemListResponse deserializes nested data.items response', () {
    final json = {
      'success': 1,
      'message': 'Restaurant menu retrieved successfully',
      'data': {
        'restaurantId': 'd8370437-f1ed-45d7-a28a-8115218cf939',
        'items': [
          {
            'id': '5eafe15b-aed2-4900-a0da-be5306fdb2f0',
            'menuSectionId': '04e49671-f201-4e7b-be61-35961520392f',
            'name': '7 Cheese pizza',
            'description': 'Cold Coffee',
            'priceHuf': 100,
            'formattedPrice': '100 HUF',
            'imageUrl': 'http://example.com/pizza.jpg',
            'status': 'ACTIVE',
          },
        ],
      },
    };

    final parsed = MenuItemListResponse.fromJson(json);
    expect(parsed.isSuccess, isTrue);
    expect(parsed.items.length, 1);
    expect(parsed.items.first.name, '7 Cheese pizza');
    expect(parsed.items.first.formattedPrice, '100 HUF');
    expect(
      parsed.items.first.categoryId,
      '04e49671-f201-4e7b-be61-35961520392f',
    );
    expect(parsed.items.first.imageUrl, 'http://example.com/pizza.jpg');
  });

  testWidgets(
      'RestaurantMenuManagePage loads menu items via GET /menu/items with loader',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final completer = Completer<MenuItemListResponse>();
    String? capturedToken;

    final mockCategoryRepo = MockMenuCategoryRepository(
      onGetList: (_) => const MenuSectionListResponse(
        success: 1,
        message: 'Menu sections retrieved successfully',
        data: [
          MenuSectionData(
            id: '04e49671-f201-4e7b-be61-35961520392f',
            name: 'Pizza',
            sortOrder: 0,
            itemsCount: 1,
          ),
        ],
      ),
    );

    final mockItemRepo = MockMenuItemRepository(
      onGetList: (token) {
        capturedToken = token;
        return completer.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: mockCategoryRepo,
          menuItemRepository: mockItemRepo,
          menuAssetRepository: MockMenuAssetRepository(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    // Switch to Menu items tab while GET /menu/items is still loading
    await tester.tap(find.text('Menu items'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(
      const MenuItemListResponse(
        success: 1,
        message: 'Restaurant menu retrieved successfully',
        items: [
          MenuItemData(
            id: '5eafe15b-aed2-4900-a0da-be5306fdb2f0',
            categoryId: '04e49671-f201-4e7b-be61-35961520392f',
            name: '7 Cheese pizza',
            description: 'Cold Coffee',
            price: '100',
            formattedPrice: '100 HUF',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedToken, 'test_token');
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('7 Cheese pizza'), findsOneWidget);
    expect(find.text('100 HUF'), findsOneWidget);
  });

  testWidgets(
      'RestaurantMenuManagePage shows loader when switching tabs',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    var categoryCalls = 0;
    Completer<MenuSectionListResponse>? secondCategoryCompleter;

    final mockCategoryRepo = MockMenuCategoryRepository(
      onGetList: (_) {
        categoryCalls++;
        if (categoryCalls == 1) {
          return const MenuSectionListResponse(
            success: 1,
            message: 'ok',
            data: [
              MenuSectionData(
                id: 'cat-1',
                name: 'Pizza',
                sortOrder: 0,
                itemsCount: 0,
              ),
            ],
          );
        }
        secondCategoryCompleter = Completer<MenuSectionListResponse>();
        return secondCategoryCompleter!.future;
      },
    );

    final mockItemRepo = MockMenuItemRepository();

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: mockCategoryRepo,
          menuItemRepository: mockItemRepo,
          menuAssetRepository: MockMenuAssetRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Menu items tab
    await tester.tap(find.text('Menu items'));
    await tester.pumpAndSettle();

    // Switch back to Categories tab -> should show loader while refreshing
    await tester.tap(find.text('Categories'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    secondCategoryCompleter!.complete(
      const MenuSectionListResponse(
        success: 1,
        message: 'ok',
        data: [
          MenuSectionData(
            id: 'cat-1',
            name: 'Pizza',
            sortOrder: 0,
            itemsCount: 0,
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(categoryCalls, 2);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Pizza'), findsOneWidget);
  });

  testWidgets(
      'RestaurantMenuManagePage updates menu item via POST /menu/items/{id} with loader',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final completer = Completer<CreateMenuItemResponse>();
    String? capturedToken;
    String? capturedItemId;
    CreateMenuItemRequest? capturedRequest;

    final mockCategoryRepo = MockMenuCategoryRepository(
      onGetList: (_) => const MenuSectionListResponse(
        success: 1,
        message: 'ok',
        data: [
          MenuSectionData(
            id: 'cc915993-29d1-4d12-af57-8a493e024bf6',
            name: 'Desserts',
            sortOrder: 0,
            itemsCount: 1,
          ),
        ],
      ),
    );

    final mockItemRepo = MockMenuItemRepository(
      onGetList: (_) => const MenuItemListResponse(
        success: 1,
        message: 'ok',
        items: [
          MenuItemData(
            id: '0f53c367-034a-4eb1-9449-756265e546b3',
            categoryId: 'cc915993-29d1-4d12-af57-8a493e024bf6',
            name: 'Ice Cream',
            description: 'Vanilla',
            price: '100',
            formattedPrice: '100 HUF',
          ),
        ],
      ),
      onUpdate: (token, itemId, req) {
        capturedToken = token;
        capturedItemId = itemId;
        capturedRequest = req;
        return completer.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: mockCategoryRepo,
          menuItemRepository: mockItemRepo,
          menuAssetRepository: MockMenuAssetRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Menu items tab
    await tester.tap(find.text('Menu items'));
    await tester.pumpAndSettle();

    // Tap edit icon on the item row
    await tester.tap(find.byIcon(Icons.edit_outlined).first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Cacio e pepe'),
      'Ice Cream 1',
    );
    await tester.enterText(
      find.widgetWithText(
        TextField,
        'e.g. Tonnarelli, pecorino romano, black pepper',
      ),
      'Choko Ice Cream',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Save changes'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(
      const CreateMenuItemResponse(
        success: 1,
        message: 'Menu item updated successfully',
        data: MenuItemData(
          id: '0f53c367-034a-4eb1-9449-756265e546b3',
          categoryId: 'cc915993-29d1-4d12-af57-8a493e024bf6',
          name: 'Ice Cream 1',
          description: 'Choko Ice Cream',
          price: '100',
          formattedPrice: '100 HUF',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedToken, 'test_token');
    expect(capturedItemId, '0f53c367-034a-4eb1-9449-756265e546b3');
    expect(capturedRequest?.itemName, 'Ice Cream 1');
    expect(capturedRequest?.description, 'Choko Ice Cream');
    expect(find.text('Ice Cream 1'), findsOneWidget);
    expect(find.text('Choko Ice Cream'), findsOneWidget);
  });

  testWidgets(
      'RestaurantMenuManagePage updates menu category via POST /menu/sections/{id} with loader',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final completer = Completer<CreateMenuSectionResponse>();
    String? capturedToken;
    String? capturedSectionId;
    CreateMenuSectionRequest? capturedRequest;

    final mockCategoryRepo = MockMenuCategoryRepository(
      onGetList: (_) => const MenuSectionListResponse(
        success: 1,
        message: 'ok',
        data: [
          MenuSectionData(
            id: 'cae726e3-7cfa-4f23-a54f-98437dd49570',
            name: 'Desserts',
            description: 'Desserts',
            sortOrder: 0,
            itemsCount: 0,
          ),
        ],
      ),
      onUpdate: (token, sectionId, req) {
        capturedToken = token;
        capturedSectionId = sectionId;
        capturedRequest = req;
        return completer.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: mockCategoryRepo,
          menuItemRepository: MockMenuItemRepository(),
          menuAssetRepository: MockMenuAssetRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap edit icon on the category card
    await tester.tap(
      find
          .byWidgetPredicate((w) => w is Icon && w.size == 16)
          .first,
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Appetizers, Starters, Wines'),
      'Desserts Updated',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'e.g. Desserts, Sweet treats'),
      'Desserts1',
    );

    await tester.tap(find.widgetWithText(ElevatedButton, 'Save changes'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(
      const CreateMenuSectionResponse(
        success: 1,
        message: 'Menu section updated successfully',
        data: MenuSectionData(
          id: 'cae726e3-7cfa-4f23-a54f-98437dd49570',
          name: 'Desserts Updated',
          description: 'Desserts1',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedToken, 'test_token');
    expect(capturedSectionId, 'cae726e3-7cfa-4f23-a54f-98437dd49570');
    expect(capturedRequest?.sectionName, 'Desserts Updated');
    expect(capturedRequest?.description, 'Desserts1');
    expect(find.text('Desserts Updated'), findsOneWidget);
  });

  test('DeleteMenuSectionResponse deserializes delete response', () {
    final json = {
      'success': 1,
      'message': 'Menu section and its items deleted successfully',
      'deletedId': 'cae726e3-7cfa-4f23-a54f-98437dd49570',
    };

    final parsed = DeleteMenuSectionResponse.fromJson(json);
    expect(parsed.isSuccess, isTrue);
    expect(parsed.deletedId, 'cae726e3-7cfa-4f23-a54f-98437dd49570');
  });

  testWidgets(
      'RestaurantMenuManagePage deletes menu category via POST /menu/sections/{id}/delete with loader',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final completer = Completer<DeleteMenuSectionResponse>();
    String? capturedToken;
    String? capturedSectionId;

    final mockCategoryRepo = MockMenuCategoryRepository(
      onGetList: (_) => const MenuSectionListResponse(
        success: 1,
        message: 'ok',
        data: [
          MenuSectionData(
            id: 'cae726e3-7cfa-4f23-a54f-98437dd49570',
            name: 'Desserts',
            description: 'Desserts',
            sortOrder: 0,
            itemsCount: 0,
          ),
        ],
      ),
      onDelete: (token, sectionId) {
        capturedToken = token;
        capturedSectionId = sectionId;
        return completer.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: mockCategoryRepo,
          menuItemRepository: MockMenuItemRepository(),
          menuAssetRepository: MockMenuAssetRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Tap delete icon (second 16px icon on the category card: pencil, trash2)
    await tester.tap(
      find
          .byWidgetPredicate((w) => w is Icon && w.size == 16)
          .at(1),
    );
    await tester.pumpAndSettle();

    expect(find.text('Delete category?'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(
      const DeleteMenuSectionResponse(
        success: 1,
        message: 'Menu section and its items deleted successfully',
        deletedId: 'cae726e3-7cfa-4f23-a54f-98437dd49570',
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedToken, 'test_token');
    expect(capturedSectionId, 'cae726e3-7cfa-4f23-a54f-98437dd49570');
    expect(find.text('Desserts'), findsNothing);
    expect(find.text('No menu categories yet'), findsOneWidget);
  });

  test('DeleteMenuItemResponse deserializes delete response', () {
    final json = {
      'success': 1,
      'message': 'Menu item deleted successfully',
      'deletedId': '0f53c367-034a-4eb1-9449-756265e546b3',
    };

    final parsed = DeleteMenuItemResponse.fromJson(json);
    expect(parsed.isSuccess, isTrue);
    expect(parsed.deletedId, '0f53c367-034a-4eb1-9449-756265e546b3');
  });

  testWidgets(
      'RestaurantMenuManagePage deletes menu item via POST /menu/items/{id}/delete with loader',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final completer = Completer<DeleteMenuItemResponse>();
    String? capturedToken;
    String? capturedItemId;

    final mockCategoryRepo = MockMenuCategoryRepository(
      onGetList: (_) => const MenuSectionListResponse(
        success: 1,
        message: 'ok',
        data: [
          MenuSectionData(
            id: 'cc915993-29d1-4d12-af57-8a493e024bf6',
            name: 'Desserts',
            sortOrder: 0,
            itemsCount: 1,
          ),
        ],
      ),
    );

    final mockItemRepo = MockMenuItemRepository(
      onGetList: (_) => const MenuItemListResponse(
        success: 1,
        message: 'ok',
        items: [
          MenuItemData(
            id: '0f53c367-034a-4eb1-9449-756265e546b3',
            categoryId: 'cc915993-29d1-4d12-af57-8a493e024bf6',
            name: 'Ice Cream 1',
            description: 'Choko Ice Cream',
            price: '100',
            formattedPrice: '100 HUF',
          ),
        ],
      ),
      onDelete: (token, itemId) {
        capturedToken = token;
        capturedItemId = itemId;
        return completer.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: mockCategoryRepo,
          menuItemRepository: mockItemRepo,
          menuAssetRepository: MockMenuAssetRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Menu items tab
    await tester.tap(find.text('Menu items'));
    await tester.pumpAndSettle();

    // Tap more options icon on the item row
    await tester.tap(find.byIcon(Icons.more_horiz_rounded).first);
    await tester.pumpAndSettle();

    // Tap Delete item in bottom sheet
    await tester.tap(find.text('Delete item'));
    await tester.pumpAndSettle();

    expect(find.text('Delete menu item?'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(
      const DeleteMenuItemResponse(
        success: 1,
        message: 'Menu item deleted successfully',
        deletedId: '0f53c367-034a-4eb1-9449-756265e546b3',
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedToken, 'test_token');
    expect(capturedItemId, '0f53c367-034a-4eb1-9449-756265e546b3');
    expect(find.text('Ice Cream 1'), findsNothing);
    expect(find.text('No menu items yet'), findsOneWidget);
  });

  test('UploadMenuAssetResponse deserializes upload response', () {
    final json = {
      'success': 1,
      'message': '1 menu asset(s) uploaded successfully',
      'data': {
        'id': '8740f4c9-7014-4cf5-901c-735d04252e1a',
        'restaurantId': 'abd0bd3a-4660-4ed7-9957-28c1f5cb9315',
        'title': 'tiramisu',
        'fileUrl':
            'http://server.keshavinfotechdemo2.com:4020/uploads/menu/menu-1796215329383-827783648.jpg',
        'fileType': 'IMAGE',
        'locale': 'en',
        'approvalStatus': 'APPROVED',
        'createdAt': '2026-12-02T12:42:10.075Z',
      },
    };

    final parsed = UploadMenuAssetResponse.fromJson(json);
    expect(parsed.isSuccess, isTrue);
    expect(parsed.data?.title, 'tiramisu');
    expect(parsed.data?.isPdf, isFalse);
    expect(
      parsed.data?.fileUrl,
      'http://server.keshavinfotechdemo2.com:4020/uploads/menu/menu-1796215329383-827783648.jpg',
    );
  });

  testWidgets(
      'RestaurantMenuManagePage shows Photos & PDF placeholder when empty and calls POST /menu/assets with loader',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final completer = Completer<UploadMenuAssetResponse>();
    String? capturedToken;
    String? capturedFilePath;

    final mockAssetRepo = MockMenuAssetRepository(
      onUpload: (token, filePath) {
        capturedToken = token;
        capturedFilePath = filePath;
        return completer.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: MockMenuCategoryRepository(),
          menuItemRepository: MockMenuItemRepository(),
          menuAssetRepository: mockAssetRepo,
          pickMenuAssetFile: () async => '/tmp/tiramisu.jpg',
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Photos & PDF tab
    await tester.tap(find.text('Photos & PDF'));
    await tester.pumpAndSettle();

    expect(find.text('No menu photos or PDF yet'), findsOneWidget);
    expect(find.text('Upload menu photos or PDF'), findsOneWidget);

    await tester.tap(find.text('Upload menu photos or PDF'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(
      const UploadMenuAssetResponse(
        success: 1,
        message: '1 menu asset(s) uploaded successfully',
        data: MenuAssetData(
          id: '8740f4c9-7014-4cf5-901c-735d04252e1a',
          title: 'tiramisu',
          fileType: 'IMAGE',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedToken, 'test_token');
    expect(capturedFilePath, '/tmp/tiramisu.jpg');
    expect(find.text('tiramisu'), findsOneWidget);
    expect(find.text('No menu photos or PDF yet'), findsNothing);
  });

  test('DeleteMenuAssetResponse deserializes delete response', () {
    final json = {
      'success': 1,
      'message': 'Menu asset deleted successfully',
      'deletedId': '8740f4c9-7014-4cf5-901c-735d04252e1a',
    };

    final parsed = DeleteMenuAssetResponse.fromJson(json);
    expect(parsed.isSuccess, isTrue);
    expect(parsed.deletedId, '8740f4c9-7014-4cf5-901c-735d04252e1a');
  });

  testWidgets(
      'RestaurantMenuManagePage updates and deletes menu asset via POST /menu/assets/{id} and /delete with loader',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final updateCompleter = Completer<UploadMenuAssetResponse>();
    final deleteCompleter = Completer<DeleteMenuAssetResponse>();
    String? updatedAssetId;
    String? updatedFilePath;
    String? deletedAssetId;
    var pickCount = 0;

    final mockAssetRepo = MockMenuAssetRepository(
      onUpload: (_, _) => const UploadMenuAssetResponse(
        success: 1,
        message: '1 menu asset(s) uploaded successfully',
        data: MenuAssetData(
          id: '8740f4c9-7014-4cf5-901c-735d04252e1a',
          title: 'tiramisu',
          fileType: 'IMAGE',
        ),
      ),
      onUpdate: (_, assetId, filePath) {
        updatedAssetId = assetId;
        updatedFilePath = filePath;
        return updateCompleter.future;
      },
      onDelete: (_, assetId) {
        deletedAssetId = assetId;
        return deleteCompleter.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: MockMenuCategoryRepository(),
          menuItemRepository: MockMenuItemRepository(),
          menuAssetRepository: mockAssetRepo,
          pickMenuAssetFile: () async {
            pickCount++;
            return pickCount == 1
                ? '/tmp/tiramisu.jpg'
                : '/tmp/tiramisu_updated.jpg';
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Photos & PDF tab and upload first asset
    await tester.tap(find.text('Photos & PDF'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Upload menu photos or PDF'));
    await tester.pumpAndSettle();
    expect(find.text('tiramisu'), findsOneWidget);

    // Tap edit icon to update asset
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    updateCompleter.complete(
      const UploadMenuAssetResponse(
        success: 1,
        message: 'Menu asset updated successfully',
        data: MenuAssetData(
          id: '8740f4c9-7014-4cf5-901c-735d04252e1a',
          title: 'tiramisu_updated',
          fileType: 'IMAGE',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(updatedAssetId, '8740f4c9-7014-4cf5-901c-735d04252e1a');
    expect(updatedFilePath, '/tmp/tiramisu_updated.jpg');
    expect(find.text('tiramisu_updated'), findsOneWidget);

    // Tap delete icon on the asset card
    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Delete menu file?'), findsOneWidget);

    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    deleteCompleter.complete(
      const DeleteMenuAssetResponse(
        success: 1,
        message: 'Menu asset deleted successfully',
        deletedId: '8740f4c9-7014-4cf5-901c-735d04252e1a',
      ),
    );
    await tester.pumpAndSettle();

    expect(deletedAssetId, '8740f4c9-7014-4cf5-901c-735d04252e1a');
    expect(find.text('tiramisu_updated'), findsNothing);
    expect(find.text('No menu photos or PDF yet'), findsOneWidget);
  });

  test('MenuAssetListResponse deserializes asset list response', () {
    final json = {
      'success': 1,
      'message': 'Menu assets retrieved successfully',
      'data': [
        {
          'id': '8994d886-9553-428e-887e-866a5410294c',
          'restaurantId': 'abd0bd3a-4660-4ed7-9957-28c1f5cb9315',
          'title': 'bowl',
          'fileUrl':
              'http://server.keshavinfotechdemo2.com:4020/uploads/menu/menu-1796375519761-297582367.jpg',
          'fileType': 'IMAGE',
          'locale': 'en',
          'approvalStatus': 'APPROVED',
          'createdAt': '2026-12-04T09:12:00.477Z',
        },
      ],
    };

    final parsed = MenuAssetListResponse.fromJson(json);
    expect(parsed.isSuccess, isTrue);
    expect(parsed.data.length, 1);
    expect(parsed.data.first.title, 'bowl');
    expect(parsed.data.first.isPdf, isFalse);
  });

  testWidgets(
      'RestaurantMenuManagePage loads Photos & PDF via GET /menu/assets with loader',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    var calls = 0;
    Completer<MenuAssetListResponse>? tabSwitchCompleter;
    String? capturedToken;

    final mockAssetRepo = MockMenuAssetRepository(
      onGetList: (token) {
        calls++;
        capturedToken = token;
        if (calls == 1) {
          return const MenuAssetListResponse(
            success: 1,
            message: 'Menu assets retrieved successfully',
            data: [],
          );
        }
        tabSwitchCompleter = Completer<MenuAssetListResponse>();
        return tabSwitchCompleter!.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: MockMenuCategoryRepository(),
          menuItemRepository: MockMenuItemRepository(),
          menuAssetRepository: mockAssetRepo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Photos & PDF tab -> triggers GET /menu/assets with loader
    await tester.tap(find.text('Photos & PDF'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    tabSwitchCompleter!.complete(
      const MenuAssetListResponse(
        success: 1,
        message: 'Menu assets retrieved successfully',
        data: [
          MenuAssetData(
            id: '8994d886-9553-428e-887e-866a5410294c',
            title: 'bowl',
            fileUrl: 'http://example.com/bowl.jpg',
            fileType: 'IMAGE',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();

    expect(calls, 2);
    expect(capturedToken, 'test_token');
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('bowl'), findsOneWidget);
  });

  testWidgets(
      'RestaurantMenuManagePage toggles menu item sold-out via POST /menu/items/{id}/sold-out with loader',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.0;
    addTearDown(tester.view.resetPhysicalSize);

    final completer = Completer<CreateMenuItemResponse>();
    String? capturedToken;
    String? capturedItemId;

    final mockCategoryRepo = MockMenuCategoryRepository(
      onGetList: (_) => const MenuSectionListResponse(
        success: 1,
        message: 'ok',
        data: [
          MenuSectionData(
            id: 'cc915993-29d1-4d12-af57-8a493e024bf6',
            name: 'Desserts',
            sortOrder: 0,
            itemsCount: 1,
          ),
        ],
      ),
    );

    final mockItemRepo = MockMenuItemRepository(
      onGetList: (_) => const MenuItemListResponse(
        success: 1,
        message: 'ok',
        items: [
          MenuItemData(
            id: '5b84636c-3c5a-4203-acc0-356d6d157ed9',
            categoryId: 'cc915993-29d1-4d12-af57-8a493e024bf6',
            name: 'Coffee',
            description: 'Cold Coffee',
            price: '100',
            formattedPrice: '100 HUF',
            isAvailable: true,
            isSoldOut: false,
          ),
        ],
      ),
      onToggleSoldOut: (token, itemId) {
        capturedToken = token;
        capturedItemId = itemId;
        return completer.future;
      },
    );

    await tester.pumpWidget(
      MaterialApp(
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: RestaurantMenuManagePage(
          menuCategoryRepository: mockCategoryRepo,
          menuItemRepository: mockItemRepo,
          menuAssetRepository: MockMenuAssetRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Switch to Menu items tab
    await tester.tap(find.text('Menu items'));
    await tester.pumpAndSettle();

    // Tap more options icon on the item row
    await tester.tap(find.byIcon(Icons.more_horiz_rounded).first);
    await tester.pumpAndSettle();

    // Tap Mark as sold out / unavailable
    await tester.tap(find.text('Mark as sold out / unavailable'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(
      const CreateMenuItemResponse(
        success: 1,
        message: 'Menu item marked as sold out',
        data: MenuItemData(
          id: '5b84636c-3c5a-4203-acc0-356d6d157ed9',
          categoryId: 'cc915993-29d1-4d12-af57-8a493e024bf6',
          name: 'Coffee',
          isAvailable: false,
          isSoldOut: true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(capturedToken, 'test_token');
    expect(capturedItemId, '5b84636c-3c5a-4203-acc0-356d6d157ed9');
    expect(find.text('Not Available'), findsOneWidget);

    // Re-open more sheet -> should now show 'Mark as available'
    await tester.tap(find.byIcon(Icons.more_horiz_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('Mark as available'), findsOneWidget);
  });
}
