import '../../models/restaurant/menu_category_api_model.dart';
import '../../services/restaurant/menu_category_service.dart';

abstract class MenuCategoryRepository {
  Future<CreateMenuSectionResponse> createMenuSection({
    required String authToken,
    required CreateMenuSectionRequest request,
  });

  Future<CreateMenuSectionResponse> updateMenuSection({
    required String authToken,
    required String sectionId,
    required CreateMenuSectionRequest request,
  });

  Future<MenuSectionListResponse> getMenuSections({
    required String authToken,
  });

  Future<DeleteMenuSectionResponse> deleteMenuSection({
    required String authToken,
    required String sectionId,
  });
}

class DefaultMenuCategoryRepository implements MenuCategoryRepository {
  final MenuCategoryService _service;

  DefaultMenuCategoryRepository({MenuCategoryService? service})
      : _service = service ?? MenuCategoryService();

  @override
  Future<CreateMenuSectionResponse> createMenuSection({
    required String authToken,
    required CreateMenuSectionRequest request,
  }) {
    return _service.createMenuSection(authToken: authToken, request: request);
  }

  @override
  Future<CreateMenuSectionResponse> updateMenuSection({
    required String authToken,
    required String sectionId,
    required CreateMenuSectionRequest request,
  }) {
    return _service.updateMenuSection(
      authToken: authToken,
      sectionId: sectionId,
      request: request,
    );
  }

  @override
  Future<MenuSectionListResponse> getMenuSections({
    required String authToken,
  }) {
    return _service.getMenuSections(authToken: authToken);
  }

  @override
  Future<DeleteMenuSectionResponse> deleteMenuSection({
    required String authToken,
    required String sectionId,
  }) {
    return _service.deleteMenuSection(
      authToken: authToken,
      sectionId: sectionId,
    );
  }
}

