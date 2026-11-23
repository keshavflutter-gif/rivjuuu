import 'package:equatable/equatable.dart';

class CustomerProfileResponse extends Equatable {
  final int success;
  final String message;
  final CustomerProfileData? data;

  const CustomerProfileResponse({
    required this.success,
    required this.message,
    this.data,
  });

  bool get isSuccess => success == 1 && data != null;

  factory CustomerProfileResponse.fromJson(Map<String, dynamic> json) {
    return CustomerProfileResponse(
      success: json['success'] is int
          ? json['success'] as int
          : int.tryParse(json['success']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] is Map<String, dynamic>
          ? CustomerProfileData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (data != null) 'data': data!.toJson(),
    };
  }

  @override
  List<Object?> get props => [success, message, data];
}

class CustomerProfileData extends Equatable {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String fullName;
  final String initials;
  final String displayName;
  final String? phone;
  final String? role;
  final String? status;
  final String? avatarUrl;
  final String? bio;
  final String? joinedAt;
  final CustomerActivityData activity;
  final CustomerSocialData social;
  final dynamic latestVisit;
  final CustomerPrivacyData? privacy;

  const CustomerProfileData({
    this.id = '',
    this.email = '',
    this.firstName = '',
    this.lastName = '',
    this.fullName = '',
    this.initials = '',
    this.displayName = '',
    this.phone,
    this.role,
    this.status,
    this.avatarUrl,
    this.bio,
    this.joinedAt,
    this.activity = const CustomerActivityData(),
    this.social = const CustomerSocialData(),
    this.latestVisit,
    this.privacy,
  });

  factory CustomerProfileData.fromJson(Map<String, dynamic> json) {
    return CustomerProfileData(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      initials: json['initials'] as String? ?? '',
      displayName: json['displayName'] as String? ?? '',
      phone: json['phone'] as String?,
      role: json['role'] as String?,
      status: json['status'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      bio: json['bio'] as String?,
      joinedAt: json['joinedAt'] as String?,
      activity: json['activity'] is Map<String, dynamic>
          ? CustomerActivityData.fromJson(
              json['activity'] as Map<String, dynamic>)
          : const CustomerActivityData(),
      social: json['social'] is Map<String, dynamic>
          ? CustomerSocialData.fromJson(json['social'] as Map<String, dynamic>)
          : const CustomerSocialData(),
      latestVisit: json['latestVisit'],
      privacy: json['privacy'] is Map<String, dynamic>
          ? CustomerPrivacyData.fromJson(
              json['privacy'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstName': firstName,
      'lastName': lastName,
      'fullName': fullName,
      'initials': initials,
      'displayName': displayName,
      if (phone != null) 'phone': phone,
      if (role != null) 'role': role,
      if (status != null) 'status': status,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (bio != null) 'bio': bio,
      if (joinedAt != null) 'joinedAt': joinedAt,
      'activity': activity.toJson(),
      'social': social.toJson(),
      if (latestVisit != null) 'latestVisit': latestVisit,
      if (privacy != null) 'privacy': privacy!.toJson(),
    };
  }

  @override
  List<Object?> get props => [
        id,
        email,
        firstName,
        lastName,
        fullName,
        initials,
        displayName,
        phone,
        role,
        status,
        avatarUrl,
        bio,
        joinedAt,
        activity,
        social,
        latestVisit,
        privacy,
      ];
}

class CustomerActivityData extends Equatable {
  final int couponHistoryCount;
  final int myRewardsCount;
  final int myGiveawaysCount;
  final int myReviewsCount;
  final int favoriteRestaurantsCount;
  final int favoriteCouponsCount;
  final int totalVisitsCount;

  const CustomerActivityData({
    this.couponHistoryCount = 0,
    this.myRewardsCount = 0,
    this.myGiveawaysCount = 0,
    this.myReviewsCount = 0,
    this.favoriteRestaurantsCount = 0,
    this.favoriteCouponsCount = 0,
    this.totalVisitsCount = 0,
  });

  factory CustomerActivityData.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val) {
      if (val is int) return val;
      if (val != null) return int.tryParse(val.toString()) ?? 0;
      return 0;
    }

    return CustomerActivityData(
      couponHistoryCount: parseInt(json['couponHistoryCount']),
      myRewardsCount: parseInt(json['myRewardsCount']),
      myGiveawaysCount: parseInt(json['myGiveawaysCount']),
      myReviewsCount: parseInt(json['myReviewsCount']),
      favoriteRestaurantsCount: parseInt(json['favoriteRestaurantsCount']),
      favoriteCouponsCount: parseInt(json['favoriteCouponsCount']),
      totalVisitsCount: parseInt(json['totalVisitsCount']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'couponHistoryCount': couponHistoryCount,
      'myRewardsCount': myRewardsCount,
      'myGiveawaysCount': myGiveawaysCount,
      'myReviewsCount': myReviewsCount,
      'favoriteRestaurantsCount': favoriteRestaurantsCount,
      'favoriteCouponsCount': favoriteCouponsCount,
      'totalVisitsCount': totalVisitsCount,
    };
  }

  @override
  List<Object?> get props => [
        couponHistoryCount,
        myRewardsCount,
        myGiveawaysCount,
        myReviewsCount,
        favoriteRestaurantsCount,
        favoriteCouponsCount,
        totalVisitsCount,
      ];
}

class CustomerSocialData extends Equatable {
  final int friendsCount;
  final int friendRequestsCount;

  const CustomerSocialData({
    this.friendsCount = 0,
    this.friendRequestsCount = 0,
  });

  factory CustomerSocialData.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val) {
      if (val is int) return val;
      if (val != null) return int.tryParse(val.toString()) ?? 0;
      return 0;
    }

    return CustomerSocialData(
      friendsCount: parseInt(json['friendsCount']),
      friendRequestsCount: parseInt(json['friendRequestsCount']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'friendsCount': friendsCount,
      'friendRequestsCount': friendRequestsCount,
    };
  }

  @override
  List<Object?> get props => [friendsCount, friendRequestsCount];
}

class CustomerPrivacyData extends Equatable {
  final String? profileVisibility;
  final String? visitVisibility;
  final String? reviewVisibility;
  final bool? hideLatestVisit;

  const CustomerPrivacyData({
    this.profileVisibility,
    this.visitVisibility,
    this.reviewVisibility,
    this.hideLatestVisit,
  });

  factory CustomerPrivacyData.fromJson(Map<String, dynamic> json) {
    return CustomerPrivacyData(
      profileVisibility: json['profileVisibility'] as String?,
      visitVisibility: json['visitVisibility'] as String?,
      reviewVisibility: json['reviewVisibility'] as String?,
      hideLatestVisit: json['hideLatestVisit'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (profileVisibility != null) 'profileVisibility': profileVisibility,
      if (visitVisibility != null) 'visitVisibility': visitVisibility,
      if (reviewVisibility != null) 'reviewVisibility': reviewVisibility,
      if (hideLatestVisit != null) 'hideLatestVisit': hideLatestVisit,
    };
  }

  @override
  List<Object?> get props => [
        profileVisibility,
        visitVisibility,
        reviewVisibility,
        hideLatestVisit,
      ];
}

class EditCustomerProfileData extends Equatable {
  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final String? updatedAt;

  const EditCustomerProfileData({
    this.id = '',
    this.email = '',
    this.fullName = '',
    this.avatarUrl,
    this.updatedAt,
  });

  factory EditCustomerProfileData.fromJson(Map<String, dynamic> json) {
    return EditCustomerProfileData(
      id: json['id'] as String? ?? '',
      email: json['email'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String?,
      updatedAt: json['updatedAt'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'fullName': fullName,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (updatedAt != null) 'updatedAt': updatedAt,
    };
  }

  @override
  List<Object?> get props => [id, email, fullName, avatarUrl, updatedAt];
}

class EditCustomerProfileResponse extends Equatable {
  final int success;
  final String message;
  final EditCustomerProfileData? data;

  const EditCustomerProfileResponse({
    required this.success,
    required this.message,
    this.data,
  });

  bool get isSuccess => success == 1;

  factory EditCustomerProfileResponse.fromJson(Map<String, dynamic> json) {
    return EditCustomerProfileResponse(
      success: json['success'] is int
          ? json['success'] as int
          : int.tryParse(json['success']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] is Map<String, dynamic>
          ? EditCustomerProfileData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      if (data != null) 'data': data!.toJson(),
    };
  }

  @override
  List<Object?> get props => [success, message, data];
}

