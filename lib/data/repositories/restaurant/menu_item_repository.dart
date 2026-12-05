import '../../models/restaurant/menu_item_api_model.dart';
import '../../services/restaurant/menu_item_service.dart';

abstract class MenuItemRepository {
  Future<CreateMenuItemResponse> createMenuItem({
    required String authToken,
    required CreateMenuItemRequest request,
  });

  Future<CreateMenuItemResponse> updateMenuItem({
    required String authToken,
    required String itemId,
    required CreateMenuItemRequest request,
  });

  Future<MenuItemListResponse> getMenuItems({
    required String authToken,
  });

  Future<DeleteMenuItemResponse> deleteMenuItem({
    required String authToken,
    required String itemId,
  });

  Future<CreateMenuItemResponse> toggleMenuItemSoldOut({
    required String authToken,
    required String itemId,
  });
}

class DefaultMenuItemRepository implements MenuItemRepository {
  final MenuItemService _service;

  DefaultMenuItemRepository({MenuItemService? service})
      : _service = service ?? MenuItemService();

  @override
  Future<CreateMenuItemResponse> createMenuItem({
    required String authToken,
    required CreateMenuItemRequest request,
  }) {
    return _service.createMenuItem(authToken: authToken, request: request);
  }

  @override
  Future<CreateMenuItemResponse> updateMenuItem({
    required String authToken,
    required String itemId,
    required CreateMenuItemRequest request,
  }) {
    return _service.updateMenuItem(
      authToken: authToken,
      itemId: itemId,
      request: request,
    );
  }

  @override
  Future<MenuItemListResponse> getMenuItems({
    required String authToken,
  }) {
    return _service.getMenuItems(authToken: authToken);
  }

  @override
  Future<DeleteMenuItemResponse> deleteMenuItem({
    required String authToken,
    required String itemId,
  }) {
    return _service.deleteMenuItem(authToken: authToken, itemId: itemId);
  }

  @override
  Future<CreateMenuItemResponse> toggleMenuItemSoldOut({
    required String authToken,
    required String itemId,
  }) {
    return _service.toggleMenuItemSoldOut(
      authToken: authToken,
      itemId: itemId,
    );
  }
}

