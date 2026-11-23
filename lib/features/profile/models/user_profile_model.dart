import 'package:equatable/equatable.dart';
import '../../../data/models/customer/customer_profile_model.dart';

class UserProfileModel extends Equatable {
  final String name;
  final String email;
  final String initials;
  final String? avatarUrl;
  final int reviewCount;
  final int favoriteRestaurantCount;
  final int favoriteCouponCount;
  final int friendsCount;
  final int friendRequestsCount;
  final int couponHistoryCount;
  final int myRewardsCount;
  final int myGiveawaysCount;
  final CustomerProfileData? rawCustomerData;

  const UserProfileModel({
    required this.name,
    required this.email,
    required this.initials,
    this.avatarUrl,
    this.reviewCount = 6,
    this.favoriteRestaurantCount = 5,
    this.favoriteCouponCount = 3,
    this.friendsCount = 32,
    this.friendRequestsCount = 2,
    this.couponHistoryCount = 0,
    this.myRewardsCount = 0,
    this.myGiveawaysCount = 0,
    this.rawCustomerData,
  });

  factory UserProfileModel.fromCustomerProfileData(CustomerProfileData data) {
    String resolvedName = data.fullName.trim();
    if (resolvedName.isEmpty) {
      resolvedName = data.displayName.trim();
    }
    if (resolvedName.isEmpty) {
      resolvedName = '${data.firstName} ${data.lastName}'.trim();
    }
    if (resolvedName.isEmpty) {
      resolvedName = data.email.isNotEmpty ? data.email : 'User';
    }

    String initials = data.initials.trim();
    if (initials.isEmpty && resolvedName.isNotEmpty) {
      final parts = resolvedName.split(RegExp(r'\s+'));
      if (parts.length > 1 && parts[1].isNotEmpty && parts[0].isNotEmpty) {
        initials = '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      } else if (parts[0].length >= 2) {
        initials = parts[0].substring(0, 2).toUpperCase();
      } else if (parts[0].isNotEmpty) {
        initials = parts[0][0].toUpperCase();
      }
    }

    return UserProfileModel(
      name: resolvedName,
      email: data.email,
      initials: initials.isNotEmpty ? initials : 'U',
      avatarUrl: data.avatarUrl,
      reviewCount: data.activity.myReviewsCount,
      favoriteRestaurantCount: data.activity.favoriteRestaurantsCount,
      favoriteCouponCount: data.activity.favoriteCouponsCount,
      friendsCount: data.social.friendsCount,
      friendRequestsCount: data.social.friendRequestsCount,
      couponHistoryCount: data.activity.couponHistoryCount,
      myRewardsCount: data.activity.myRewardsCount,
      myGiveawaysCount: data.activity.myGiveawaysCount,
      rawCustomerData: data,
    );
  }

  UserProfileModel copyWith({
    String? name,
    String? email,
    String? initials,
    String? avatarUrl,
    int? reviewCount,
    int? favoriteRestaurantCount,
    int? favoriteCouponCount,
    int? friendsCount,
    int? friendRequestsCount,
    int? couponHistoryCount,
    int? myRewardsCount,
    int? myGiveawaysCount,
    CustomerProfileData? rawCustomerData,
  }) {
    return UserProfileModel(
      name: name ?? this.name,
      email: email ?? this.email,
      initials: initials ?? this.initials,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      reviewCount: reviewCount ?? this.reviewCount,
      favoriteRestaurantCount:
          favoriteRestaurantCount ?? this.favoriteRestaurantCount,
      favoriteCouponCount: favoriteCouponCount ?? this.favoriteCouponCount,
      friendsCount: friendsCount ?? this.friendsCount,
      friendRequestsCount: friendRequestsCount ?? this.friendRequestsCount,
      couponHistoryCount: couponHistoryCount ?? this.couponHistoryCount,
      myRewardsCount: myRewardsCount ?? this.myRewardsCount,
      myGiveawaysCount: myGiveawaysCount ?? this.myGiveawaysCount,
      rawCustomerData: rawCustomerData ?? this.rawCustomerData,
    );
  }

  @override
  List<Object?> get props => [
        name,
        email,
        initials,
        avatarUrl,
        reviewCount,
        favoriteRestaurantCount,
        favoriteCouponCount,
        friendsCount,
        friendRequestsCount,
        couponHistoryCount,
        myRewardsCount,
        myGiveawaysCount,
        rawCustomerData,
      ];
}
