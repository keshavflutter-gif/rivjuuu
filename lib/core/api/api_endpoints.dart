class ApiEndpoints {
  ApiEndpoints._();

  /// Backend Base URL
  static const String baseUrl = 'http://server.keshavinfotechdemo2.com:4020';

  /// Customer Registration Endpoint
  static const String registerCustomer = '/auth/register/customer';

  /// Restaurant Registration Endpoint
  static const String registerRestaurant = '/auth/register/restaurant';

  /// Restaurant Category Endpoint
  static const String restaurantCategory = '/restaurant-category';

  /// Customer Profile Endpoint
  static const String customerProfile = '/customer/profile';

  /// Customer Settings Endpoint
  static const String customerSettings = '/customer/settings';

  /// Restaurant Settings Endpoint
  static const String restaurantSettings = '/restaurant/settings';

  /// Restaurant Profile Endpoint
  static const String restaurantProfile = '/restaurant/profile';

  /// Menu Sections (Categories) Endpoint
  static const String menuSections = '/menu/sections';

  /// Menu Items Endpoint
  static const String menuItems = '/menu/items';

  /// Menu Assets (Photos & PDF) Endpoint
  static const String menuAssets = '/menu/assets';

  /// Static Pages Endpoint
  static const String staticPages = '/staticpage';

  /// Coupon List Endpoint
  static const String couponList = '/coupon';

  /// Coupon Create Endpoint
  static const String couponCreate = '/coupon/create';

  /// Login Endpoint
  static const String login = '/auth/login';

  /// Logout Endpoint
  static const String logout = '/auth/logout';

  /// Helper to get full URLs
  static String get fullRegisterCustomerUrl => '$baseUrl$registerCustomer';
  static String get fullRegisterRestaurantUrl => '$baseUrl$registerRestaurant';
  static String get fullRestaurantCategoryUrl => '$baseUrl$restaurantCategory';
  static String get fullCustomerProfileUrl => '$baseUrl$customerProfile';
  static String get fullCustomerSettingsUrl => '$baseUrl$customerSettings';
  static String get fullRestaurantSettingsUrl => '$baseUrl$restaurantSettings';
  static String get fullRestaurantProfileUrl => '$baseUrl$restaurantProfile';
  static String get fullMenuSectionsUrl => '$baseUrl$menuSections';
  static String get fullMenuItemsUrl => '$baseUrl$menuItems';
  static String get fullMenuAssetsUrl => '$baseUrl$menuAssets';
  static String get fullStaticPagesUrl => '$baseUrl$staticPages';
  static String get fullCouponListUrl => '$baseUrl$couponList';
  static String get fullCouponCreateUrl => '$baseUrl$couponCreate';
  static String get fullLoginUrl => '$baseUrl$login';
  static String get fullLogoutUrl => '$baseUrl$logout';

  /// Timeouts
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);
  static const Duration sendTimeout = Duration(seconds: 15);
}

