import 'package:equatable/equatable.dart';

class RestaurantSettingsResponse extends Equatable {
  final int success;
  final String message;
  final RestaurantSettingsData? data;

  const RestaurantSettingsResponse({
    required this.success,
    required this.message,
    this.data,
  });

  bool get isSuccess => success == 1 && data != null;

  factory RestaurantSettingsResponse.fromJson(Map<String, dynamic> json) {
    return RestaurantSettingsResponse(
      success: json['success'] is int
          ? json['success'] as int
          : int.tryParse(json['success']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] is Map<String, dynamic>
          ? RestaurantSettingsData.fromJson(
              json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class RestaurantSettingsData extends Equatable {
  final String restaurantId;
  final String restaurantName;
  final String restaurantSlug;
  final String language;
  final String languageLabel;
  final bool couponRedemptions;
  final bool giveawayUpdates;
  final bool loyaltyRewards;
  final bool subscriptionBilling;

  const RestaurantSettingsData({
    this.restaurantId = '',
    this.restaurantName = '',
    this.restaurantSlug = '',
    this.language = 'en',
    this.languageLabel = 'English',
    this.couponRedemptions = true,
    this.giveawayUpdates = true,
    this.loyaltyRewards = false,
    this.subscriptionBilling = true,
  });

  factory RestaurantSettingsData.fromJson(Map<String, dynamic> json) {
    final account = json['account'] is Map<String, dynamic>
        ? json['account'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final notifications = json['notifications'] is Map<String, dynamic>
        ? json['notifications'] as Map<String, dynamic>
        : const <String, dynamic>{};

    return RestaurantSettingsData(
      restaurantId: json['restaurantId'] as String? ?? '',
      restaurantName: json['restaurantName'] as String? ?? '',
      restaurantSlug: json['restaurantSlug'] as String? ?? '',
      language: (json['language'] as String?) ??
          (account['language'] as String?) ??
          'en',
      languageLabel: (json['languageLabel'] as String?) ??
          (account['languageLabel'] as String?) ??
          'English',
      couponRedemptions: (json['couponRedemptions'] as bool?) ??
          (notifications['couponRedemptions'] as bool?) ??
          true,
      giveawayUpdates: (json['giveawayUpdates'] as bool?) ??
          (notifications['giveawayUpdates'] as bool?) ??
          true,
      loyaltyRewards: (json['loyaltyRewards'] as bool?) ??
          (notifications['loyaltyRewards'] as bool?) ??
          false,
      subscriptionBilling: (json['subscriptionBilling'] as bool?) ??
          (notifications['subscriptionBilling'] as bool?) ??
          (notifications['subscriptionAndBilling'] as bool?) ??
          true,
    );
  }

  @override
  List<Object?> get props => [
        restaurantId,
        restaurantName,
        restaurantSlug,
        language,
        languageLabel,
        couponRedemptions,
        giveawayUpdates,
        loyaltyRewards,
        subscriptionBilling,
      ];
}

class UpdateRestaurantSettingsRequest extends Equatable {
  final String language;
  final bool couponRedemptions;
  final bool giveawayUpdates;
  final bool loyaltyRewards;
  final bool subscriptionBilling;

  const UpdateRestaurantSettingsRequest({
    required this.language,
    required this.couponRedemptions,
    required this.giveawayUpdates,
    required this.loyaltyRewards,
    required this.subscriptionBilling,
  });

  Map<String, dynamic> toJson() {
    return {
      'language': language,
      'couponRedemptions': couponRedemptions,
      'giveawayUpdates': giveawayUpdates,
      'loyaltyRewards': loyaltyRewards,
      'subscriptionBilling': subscriptionBilling,
    };
  }

  @override
  List<Object?> get props => [
        language,
        couponRedemptions,
        giveawayUpdates,
        loyaltyRewards,
        subscriptionBilling,
      ];
}

