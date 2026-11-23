import '../../models/restaurant/restaurant_category_model.dart';
import '../../services/category/category_service.dart';

abstract class CategoryRepository {
  Future<List<RestaurantCategoryModel>> getCategories({String? locale});
}

class DefaultCategoryRepository implements CategoryRepository {
  final CategoryService _service;

  DefaultCategoryRepository({CategoryService? service})
      : _service = service ?? CategoryService();

  @override
  Future<List<RestaurantCategoryModel>> getCategories({String? locale}) async {
    return _service.getCategories(locale: locale);
  }
}

