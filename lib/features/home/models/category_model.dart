import 'package:equatable/equatable.dart';
import '../../../data/models/restaurant/restaurant_category_model.dart';

class CategoryModel extends Equatable {
  final String id;
  final String slug;
  final String title;
  final String imagePath;
  final RestaurantCategoryModel? raw;

  const CategoryModel({
    this.id = '',
    this.slug = '',
    required this.title,
    required this.imagePath,
    this.raw,
  });

  factory CategoryModel.fromRestaurantCategory(
    RestaurantCategoryModel category, {
    String? localeCode,
  }) {
    final title = localeCode != null
        ? category.localizedName(localeCode)
        : category.name;
    final image = (category.imageUrl != null && category.imageUrl!.isNotEmpty)
        ? category.imageUrl!
        : category.defaultAssetImage;
    return CategoryModel(
      id: category.id,
      slug: category.slug,
      title: title,
      imagePath: image,
      raw: category,
    );
  }

  String localizedTitle(String localeCode) {
    if (raw != null) {
      return raw!.localizedName(localeCode);
    }
    return title;
  }

  @override
  List<Object?> get props => [id, slug, title, imagePath, raw];
}
