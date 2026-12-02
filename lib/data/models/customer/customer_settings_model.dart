import 'package:equatable/equatable.dart';

class CustomerSettingsResponse extends Equatable {
  final int success;
  final String message;
  final CustomerSettingsData? data;

  const CustomerSettingsResponse({
    required this.success,
    required this.message,
    this.data,
  });

  bool get isSuccess => success == 1 && data != null;

  factory CustomerSettingsResponse.fromJson(Map<String, dynamic> json) {
    return CustomerSettingsResponse(
      success: json['success'] is int
          ? json['success'] as int
          : int.tryParse(json['success']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] is Map<String, dynamic>
          ? CustomerSettingsData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class CustomerSettingsData extends Equatable {
  final CustomerAccountSettings account;
  final CustomerPrivacySettingsData privacy;
  final CustomerNotificationSettings notifications;

  const CustomerSettingsData({
    this.account = const CustomerAccountSettings(),
    this.privacy = const CustomerPrivacySettingsData(),
    this.notifications = const CustomerNotificationSettings(),
  });

  factory CustomerSettingsData.fromJson(Map<String, dynamic> json) {
    return CustomerSettingsData(
      account: json['account'] is Map<String, dynamic>
          ? CustomerAccountSettings.fromJson(
              json['account'] as Map<String, dynamic>)
          : const CustomerAccountSettings(),
      privacy: json['privacy'] is Map<String, dynamic>
          ? CustomerPrivacySettingsData.fromJson(
              json['privacy'] as Map<String, dynamic>)
          : const CustomerPrivacySettingsData(),
      notifications: json['notifications'] is Map<String, dynamic>
          ? CustomerNotificationSettings.fromJson(
              json['notifications'] as Map<String, dynamic>)
          : const CustomerNotificationSettings(),
    );
  }

  @override
  List<Object?> get props => [account, privacy, notifications];
}

class CustomerAccountSettings extends Equatable {
  final String language;
  final String languageLabel;

  const CustomerAccountSettings({
    this.language = 'en',
    this.languageLabel = 'English',
  });

  factory CustomerAccountSettings.fromJson(Map<String, dynamic> json) {
    return CustomerAccountSettings(
      language: json['language'] as String? ?? 'en',
      languageLabel: json['languageLabel'] as String? ?? 'English',
    );
  }

  @override
  List<Object?> get props => [language, languageLabel];
}

class CustomerPrivacySettingsData extends Equatable {
  final String profileVisibility;
  final String profileVisibilityLabel;
  final String visitVisibility;
  final String visitVisibilityLabel;
  final String reviewVisibility;
  final String reviewVisibilityLabel;
  final bool hideLatestVisit;

  const CustomerPrivacySettingsData({
    this.profileVisibility = 'FRIENDS_ONLY',
    this.profileVisibilityLabel = 'Friends only',
    this.visitVisibility = 'FRIENDS_ONLY',
    this.visitVisibilityLabel = 'Friends only',
    this.reviewVisibility = 'PUBLIC',
    this.reviewVisibilityLabel = 'Public',
    this.hideLatestVisit = false,
  });

  factory CustomerPrivacySettingsData.fromJson(Map<String, dynamic> json) {
    return CustomerPrivacySettingsData(
      profileVisibility: json['profileVisibility'] as String? ?? 'FRIENDS_ONLY',
      profileVisibilityLabel:
          json['profileVisibilityLabel'] as String? ?? 'Friends only',
      visitVisibility: json['visitVisibility'] as String? ?? 'FRIENDS_ONLY',
      visitVisibilityLabel:
          json['visitVisibilityLabel'] as String? ?? 'Friends only',
      reviewVisibility: json['reviewVisibility'] as String? ?? 'PUBLIC',
      reviewVisibilityLabel:
          json['reviewVisibilityLabel'] as String? ?? 'Public',
      hideLatestVisit: json['hideLatestVisit'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        profileVisibility,
        profileVisibilityLabel,
        visitVisibility,
        visitVisibilityLabel,
        reviewVisibility,
        reviewVisibilityLabel,
        hideLatestVisit,
      ];
}

class CustomerNotificationSettings extends Equatable {
  final bool couponsAndOffers;
  final bool rewardsAndGiveaways;
  final bool friendsAndReviews;

  const CustomerNotificationSettings({
    this.couponsAndOffers = true,
    this.rewardsAndGiveaways = true,
    this.friendsAndReviews = false,
  });

  factory CustomerNotificationSettings.fromJson(Map<String, dynamic> json) {
    return CustomerNotificationSettings(
      couponsAndOffers: json['couponsAndOffers'] as bool? ?? true,
      rewardsAndGiveaways: json['rewardsAndGiveaways'] as bool? ?? true,
      friendsAndReviews: json['friendsAndReviews'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [
        couponsAndOffers,
        rewardsAndGiveaways,
        friendsAndReviews,
      ];
}

class UpdateCustomerSettingsRequest extends Equatable {
  final String profileAndActivity;
  final String latestVisit;
  final String reviews;
  final bool couponsAndOffers;
  final bool rewardsAndGiveaways;
  final bool friendsAndReviews;
  final String language;

  const UpdateCustomerSettingsRequest({
    required this.profileAndActivity,
    required this.latestVisit,
    required this.reviews,
    required this.couponsAndOffers,
    required this.rewardsAndGiveaways,
    required this.friendsAndReviews,
    required this.language,
  });

  Map<String, dynamic> toJson() {
    return {
      'profileAndActivity': profileAndActivity,
      'latestVisit': latestVisit,
      'reviews': reviews,
      'couponsAndOffers': couponsAndOffers,
      'rewardsAndGiveaways': rewardsAndGiveaways,
      'friendsAndReviews': friendsAndReviews,
      'language': language,
    };
  }

  @override
  List<Object?> get props => [
        profileAndActivity,
        latestVisit,
        reviews,
        couponsAndOffers,
        rewardsAndGiveaways,
        friendsAndReviews,
        language,
      ];
}

