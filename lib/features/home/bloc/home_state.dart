import 'package:equatable/equatable.dart';
import '../models/category_model.dart';
import '../models/restaurant_model.dart';
import '../models/hot_offer_model.dart';
import '../models/giveaway_model.dart';

class HomeState extends Equatable {
  final int currentNavIndex;
  final List<CategoryModel> categories;
  final bool isCategoriesLoading;
  final String? categoriesError;
  final List<RestaurantModel> nearbyRestaurants;
  final List<HotOfferModel> hotOffers;
  final List<RestaurantModel> recommendedRestaurants;
  final List<GiveawayModel> giveaways;
  final bool isLoading;

  const HomeState({
    this.currentNavIndex = 0,
    this.categories = const [],
    this.isCategoriesLoading = false,
    this.categoriesError,
    this.nearbyRestaurants = const [],
    this.hotOffers = const [],
    this.recommendedRestaurants = const [],
    this.giveaways = const [],
    this.isLoading = true,
  });

  HomeState copyWith({
    int? currentNavIndex,
    List<CategoryModel>? categories,
    bool? isCategoriesLoading,
    String? categoriesError,
    List<RestaurantModel>? nearbyRestaurants,
    List<HotOfferModel>? hotOffers,
    List<RestaurantModel>? recommendedRestaurants,
    List<GiveawayModel>? giveaways,
    bool? isLoading,
  }) {
    return HomeState(
      currentNavIndex: currentNavIndex ?? this.currentNavIndex,
      categories: categories ?? this.categories,
      isCategoriesLoading: isCategoriesLoading ?? this.isCategoriesLoading,
      categoriesError: categoriesError,
      nearbyRestaurants: nearbyRestaurants ?? this.nearbyRestaurants,
      hotOffers: hotOffers ?? this.hotOffers,
      recommendedRestaurants:
          recommendedRestaurants ?? this.recommendedRestaurants,
      giveaways: giveaways ?? this.giveaways,
      isLoading: isLoading ?? this.isLoading,
    );
  }

  @override
  List<Object?> get props => [
        currentNavIndex,
        categories,
        isCategoriesLoading,
        categoriesError,
        nearbyRestaurants,
        hotOffers,
        recommendedRestaurants,
        giveaways,
        isLoading,
      ];
}
