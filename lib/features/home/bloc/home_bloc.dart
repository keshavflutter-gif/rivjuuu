import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/constants/app_assets.dart';
import '../../../data/repositories/category/category_repository.dart';
import '../models/category_model.dart';
import '../models/restaurant_model.dart';
import '../models/hot_offer_model.dart';
import '../models/giveaway_model.dart';
import 'home_event.dart';
import 'home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final CategoryRepository _categoryRepository;

  HomeBloc({CategoryRepository? categoryRepository})
      : _categoryRepository = categoryRepository ?? DefaultCategoryRepository(),
        super(const HomeState(isLoading: true)) {
    on<HomeLoaded>(_onHomeLoaded);
    on<HomeRefreshed>(_onHomeRefreshed);
    on<HomeCategoriesRefreshRequested>(_onCategoriesRefreshRequested);
    on<HomeNavChanged>(_onHomeNavChanged);
    on<HomeFavoriteToggled>(_onHomeFavoriteToggled);
    on<HomeGiveawayJoinToggled>(_onHomeGiveawayJoinToggled);

    add(const HomeLoaded());
  }

  Future<void> _onHomeLoaded(HomeLoaded event, Emitter<HomeState> emit) async {
    emit(state.copyWith(
      isLoading: true,
      isCategoriesLoading: true,
      categoriesError: null,
      nearbyRestaurants: const [
        RestaurantModel(
          id: 'nearby-1',
          name: 'Trattoria Nonna Rosa',
          imagePath: AppAssets.pasta,
          badgeText: '20% OFF',
          rating: '8.9',
          cuisine: 'Italian',
          distance: '1.2 km',
        ),
        RestaurantModel(
          id: 'nearby-2',
          name: 'Bamba Burger Bar',
          imagePath: AppAssets.burger,
          badgeText: '1+1',
          rating: '8.4',
          cuisine: 'Burgers',
          distance: '650 m',
        ),
        RestaurantModel(
          id: 'nearby-3',
          name: 'Café Mókus',
          imagePath: AppAssets.coffee,
          rating: '9.0',
          cuisine: 'Café',
          distance: '400 m',
        ),
      ],
      hotOffers: const [
        HotOfferModel(
          discount: '20%',
          label: 'OFF',
          category: 'Discount',
          title: '20% off your bill',
          condition: 'Min. spend 5,000 HUF',
          restaurant: 'Trattoria Nonna Rosa',
          distance: '1.2 km',
        ),
        HotOfferModel(
          discount: '1+1',
          label: 'BURGER',
          category: 'Buy one, get one',
          title: 'Second burger free',
          condition: 'Classic menu only',
          restaurant: 'Bamba Burger Bar',
          distance: '650 m',
        ),
        HotOfferModel(
          discount: '',
          label: 'HAPPY HOUR',
          category: 'Happy hour',
          title: 'Two cocktails for one',
          condition: 'Mon–Fri, 16:00–18:00',
          restaurant: 'Smoke & Fire Grill',
          distance: '3.1 km',
          isDark: true,
        ),
        HotOfferModel(
          discount: '',
          label: 'FREE',
          category: 'Gift item',
          title: 'Free dessert',
          condition: 'With any main course',
          restaurant: 'Café Mókus',
          distance: '400 m',
        ),
      ],
      recommendedRestaurants: const [
        RestaurantModel(
          id: 'rec-1',
          name: 'Kōya Sushi & Ramen',
          imagePath: AppAssets.sushi,
          badgeText: 'Featured',
          isFavorite: true,
          rating: '9.2',
          cuisine: 'Asian',
          distance: '2.4 km',
          perkText: '3 coupons · Loyalty rewards',
        ),
        RestaurantModel(
          id: 'rec-2',
          name: 'Masala House',
          imagePath: AppAssets.indian,
          badgeText: 'FREE DESSERT',
          rating: '8.7',
          cuisine: 'Indian',
          distance: '1.8 km',
          perkText: '2 coupons',
        ),
      ],
      giveaways: const [
        GiveawayModel(
          id: 'gw-1',
          restaurant: 'Trattoria Nonna Rosa',
          title: 'Win dinner for two',
          meta: 'Closes 14 Oct',
          imagePath: AppAssets.table,
          isJoined: false,
        ),
        GiveawayModel(
          id: 'gw-2',
          restaurant: 'Café Mókus',
          title: 'Free dessert every day this week',
          meta: 'Closes 9 Oct',
          imagePath: AppAssets.tiramisu,
          isJoined: true,
        ),
      ],
    ));

    await _fetchCategories(emit, locale: event.locale);
  }

  Future<void> _onHomeRefreshed(
    HomeRefreshed event,
    Emitter<HomeState> emit,
  ) async {
    try {
      final categories = await _categoryRepository.getCategories(locale: event.locale);
      final liveCategories = categories
          .map((c) => CategoryModel.fromRestaurantCategory(c, localeCode: event.locale))
          .toList();
      emit(state.copyWith(
        categories: liveCategories,
        isCategoriesLoading: false,
        isLoading: false,
        categoriesError: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        isCategoriesLoading: false,
        isLoading: false,
        categoriesError: e.toString(),
      ));
    } finally {
      if (event.completer != null && !event.completer!.isCompleted) {
        event.completer!.complete();
      }
    }
  }

  Future<void> _onCategoriesRefreshRequested(
    HomeCategoriesRefreshRequested event,
    Emitter<HomeState> emit,
  ) async {
    emit(state.copyWith(isCategoriesLoading: true, categoriesError: null));
    await _fetchCategories(emit, locale: event.locale);
  }

  Future<void> _fetchCategories(
    Emitter<HomeState> emit, {
    String? locale,
  }) async {
    try {
      final categories = await _categoryRepository.getCategories(locale: locale);
      final liveCategories = categories
          .map((c) => CategoryModel.fromRestaurantCategory(c, localeCode: locale))
          .toList();
      emit(state.copyWith(
        categories: liveCategories,
        isCategoriesLoading: false,
        isLoading: false,
        categoriesError: null,
      ));
    } catch (e) {
      emit(state.copyWith(
        isCategoriesLoading: false,
        isLoading: false,
        categoriesError: e.toString(),
      ));
    }
  }

  void _onHomeNavChanged(HomeNavChanged event, Emitter<HomeState> emit) {
    emit(state.copyWith(currentNavIndex: event.navIndex));
  }

  void _onHomeFavoriteToggled(
    HomeFavoriteToggled event,
    Emitter<HomeState> emit,
  ) {
    final updatedNearby = state.nearbyRestaurants.map((r) {
      if (r.id == event.restaurantId) {
        return r.copyWith(isFavorite: !r.isFavorite);
      }
      return r;
    }).toList();

    final updatedRec = state.recommendedRestaurants.map((r) {
      if (r.id == event.restaurantId) {
        return r.copyWith(isFavorite: !r.isFavorite);
      }
      return r;
    }).toList();

    emit(state.copyWith(
      nearbyRestaurants: updatedNearby,
      recommendedRestaurants: updatedRec,
    ));
  }

  void _onHomeGiveawayJoinToggled(
    HomeGiveawayJoinToggled event,
    Emitter<HomeState> emit,
  ) {
    final updatedGw = state.giveaways.map((gw) {
      if (gw.id == event.giveawayId) {
        return gw.copyWith(isJoined: !gw.isJoined);
      }
      return gw;
    }).toList();

    emit(state.copyWith(giveaways: updatedGw));
  }
}
