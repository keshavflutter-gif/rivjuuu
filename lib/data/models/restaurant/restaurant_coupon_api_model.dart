class CouponTranslationInput {
  final String locale;
  final String title;
  final String description;
  final String termsAndConditions;

  const CouponTranslationInput({
    required this.locale,
    required this.title,
    required this.description,
    required this.termsAndConditions,
  });

  Map<String, dynamic> toJson() => {
        'locale': locale,
        'title': title,
        'description': description,
        'termsAndConditions': termsAndConditions,
      };
}

class CreateCouponRequest {
  final String type;
  final String title;
  final String description;
  final String? giftDescription;
  final int? discountPercent;
  final int? fixedDiscountHuf;
  final int? fixedMenuPriceHuf;
  final String? validFrom;
  final String? validUntil;
  final List<String> availableDays;
  final String? startTime;
  final String? endTime;
  final int? minimumPurchaseHuf;
  final int maxUsesPerCustomer;
  final int? maxTotalUses;
  final bool firstTimeOnly;
  final String termsAndConditions;
  final int pointsAwarded;
  final bool publishAsActive;
  final String locale;
  final List<CouponTranslationInput> translations;

  const CreateCouponRequest({
    required this.type,
    required this.title,
    required this.description,
    this.giftDescription,
    this.discountPercent,
    this.fixedDiscountHuf,
    this.fixedMenuPriceHuf,
    this.validFrom,
    this.validUntil,
    required this.availableDays,
    this.startTime,
    this.endTime,
    this.minimumPurchaseHuf,
    required this.maxUsesPerCustomer,
    this.maxTotalUses,
    required this.firstTimeOnly,
    required this.termsAndConditions,
    required this.pointsAwarded,
    required this.publishAsActive,
    this.locale = 'en',
    this.translations = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'type': type,
      'title': title,
      'description': description,
      if (giftDescription != null && giftDescription!.isNotEmpty)
        'giftDescription': giftDescription,
      if (discountPercent != null) 'discountPercent': discountPercent,
      if (fixedDiscountHuf != null) 'fixedDiscountHuf': fixedDiscountHuf,
      if (fixedMenuPriceHuf != null) 'fixedMenuPriceHuf': fixedMenuPriceHuf,
      if (validFrom != null && validFrom!.isNotEmpty) 'validFrom': validFrom,
      if (validUntil != null && validUntil!.isNotEmpty)
        'validUntil': validUntil,
      'availableDays': availableDays,
      if (startTime != null && startTime!.isNotEmpty) 'startTime': startTime,
      if (endTime != null && endTime!.isNotEmpty) 'endTime': endTime,
      if (minimumPurchaseHuf != null)
        'minimumPurchaseHuf': minimumPurchaseHuf,
      'maxUsesPerCustomer': maxUsesPerCustomer,
      if (maxTotalUses != null) 'maxTotalUses': maxTotalUses,
      'firstTimeOnly': firstTimeOnly,
      'termsAndConditions': termsAndConditions,
      'pointsAwarded': pointsAwarded,
      'publishAsActive': publishAsActive,
      'locale': locale,
      'translations': translations.map((e) => e.toJson()).toList(),
    };
  }
}

class UpdateCouponRequest {
  final String title;
  final String description;
  final int? discountPercent;
  final int? fixedDiscountHuf;
  final String? giftDescription;
  final String? validFrom;
  final String? validUntil;
  final List<String> availableDays;
  final String? startTime;
  final String? endTime;
  final int? minimumPurchaseHuf;
  final int maxUsesPerCustomer;
  final int? maxTotalUses;
  final bool firstTimeOnly;
  final String termsAndConditions;
  final int pointsAwarded;
  final String status;
  final String locale;

  const UpdateCouponRequest({
    required this.title,
    required this.description,
    this.discountPercent,
    this.fixedDiscountHuf,
    this.giftDescription,
    this.validFrom,
    this.validUntil,
    required this.availableDays,
    this.startTime,
    this.endTime,
    this.minimumPurchaseHuf,
    required this.maxUsesPerCustomer,
    this.maxTotalUses,
    required this.firstTimeOnly,
    required this.termsAndConditions,
    required this.pointsAwarded,
    required this.status,
    this.locale = 'en',
  });

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      if (discountPercent != null) 'discountPercent': discountPercent,
      if (fixedDiscountHuf != null) 'fixedDiscountHuf': fixedDiscountHuf,
      if (giftDescription != null && giftDescription!.isNotEmpty)
        'giftDescription': giftDescription,
      if (validFrom != null && validFrom!.isNotEmpty) 'validFrom': validFrom,
      if (validUntil != null && validUntil!.isNotEmpty)
        'validUntil': validUntil,
      'availableDays': availableDays,
      if (startTime != null && startTime!.isNotEmpty) 'startTime': startTime,
      if (endTime != null && endTime!.isNotEmpty) 'endTime': endTime,
      if (minimumPurchaseHuf != null)
        'minimumPurchaseHuf': minimumPurchaseHuf,
      'maxUsesPerCustomer': maxUsesPerCustomer,
      if (maxTotalUses != null) 'maxTotalUses': maxTotalUses,
      'firstTimeOnly': firstTimeOnly,
      'termsAndConditions': termsAndConditions,
      'pointsAwarded': pointsAwarded,
      'status': status,
      'locale': locale,
    };
  }
}

class CouponTranslationModel {
  final String id;
  final String couponId;
  final String locale;
  final String title;
  final String description;
  final String termsAndConditions;
  final String approvalStatus;
  final String? reviewedBy;
  final String? reviewedAt;
  final String? createdAt;

  const CouponTranslationModel({
    required this.id,
    required this.couponId,
    required this.locale,
    required this.title,
    required this.description,
    required this.termsAndConditions,
    required this.approvalStatus,
    this.reviewedBy,
    this.reviewedAt,
    this.createdAt,
  });

  factory CouponTranslationModel.fromJson(Map<String, dynamic> json) {
    return CouponTranslationModel(
      id: (json['id'] ?? '').toString(),
      couponId: (json['couponId'] ?? '').toString(),
      locale: (json['locale'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      termsAndConditions: (json['termsAndConditions'] ?? '').toString(),
      approvalStatus: (json['approvalStatus'] ?? '').toString(),
      reviewedBy: json['reviewedBy']?.toString(),
      reviewedAt: json['reviewedAt']?.toString(),
      createdAt: json['createdAt']?.toString(),
    );
  }
}

class RestaurantCouponModel {
  final String id;
  final String restaurantId;
  final String type;
  final String typeLabel;
  final String benefitLabel;
  final String title;
  final String description;
  final String termsAndConditions;
  final String status;
  final String displayStatus;
  final String tab;
  final int? discountPercent;
  final int? fixedDiscountHuf;
  final int? minimumPurchaseHuf;
  final String? giftDescription;
  final int? fixedMenuPriceHuf;
  final String? validFrom;
  final String? validUntil;
  final List<String> availableDays;
  final String? startTime;
  final String? endTime;
  final int? maxTotalUses;
  final int maxUsesPerCustomer;
  final int pointsAwarded;
  final bool firstTimeOnly;
  final int redeemedCount;
  final int viewsCount;
  final int claimsCount;
  final List<CouponTranslationModel> translations;
  final String? createdAt;
  final String? updatedAt;

  const RestaurantCouponModel({
    required this.id,
    required this.restaurantId,
    required this.type,
    required this.typeLabel,
    required this.benefitLabel,
    required this.title,
    required this.description,
    required this.termsAndConditions,
    required this.status,
    required this.displayStatus,
    required this.tab,
    this.discountPercent,
    this.fixedDiscountHuf,
    this.minimumPurchaseHuf,
    this.giftDescription,
    this.fixedMenuPriceHuf,
    this.validFrom,
    this.validUntil,
    this.availableDays = const [],
    this.startTime,
    this.endTime,
    this.maxTotalUses,
    this.maxUsesPerCustomer = 1,
    this.pointsAwarded = 0,
    this.firstTimeOnly = false,
    this.redeemedCount = 0,
    this.viewsCount = 0,
    this.claimsCount = 0,
    this.translations = const [],
    this.createdAt,
    this.updatedAt,
  });

  static int? _parseIntNullable(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString());
  }

  static int _parseInt(dynamic value, {int fallback = 0}) {
    return _parseIntNullable(value) ?? fallback;
  }

  factory RestaurantCouponModel.fromJson(Map<String, dynamic> json) {
    final rawDays = json['availableDays'];
    final days = rawDays is List
        ? rawDays.map((e) => e.toString()).toList()
        : const <String>[];

    final rawTranslations = json['translations'];
    final translations = rawTranslations is List
        ? rawTranslations
            .whereType<Map<String, dynamic>>()
            .map(CouponTranslationModel.fromJson)
            .toList()
        : const <CouponTranslationModel>[];

    return RestaurantCouponModel(
      id: (json['id'] ?? '').toString(),
      restaurantId: (json['restaurantId'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      typeLabel: (json['typeLabel'] ?? '').toString(),
      benefitLabel: (json['benefitLabel'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      termsAndConditions: (json['termsAndConditions'] ?? '').toString(),
      status: (json['status'] ?? '').toString(),
      displayStatus: (json['displayStatus'] ?? '').toString(),
      tab: (json['tab'] ?? '').toString(),
      discountPercent: _parseIntNullable(json['discountPercent']),
      fixedDiscountHuf: _parseIntNullable(json['fixedDiscountHuf']),
      minimumPurchaseHuf: _parseIntNullable(json['minimumPurchaseHuf']),
      giftDescription: json['giftDescription']?.toString(),
      fixedMenuPriceHuf: _parseIntNullable(json['fixedMenuPriceHuf']),
      validFrom: json['validFrom']?.toString(),
      validUntil: json['validUntil']?.toString(),
      availableDays: days,
      startTime: json['startTime']?.toString(),
      endTime: json['endTime']?.toString(),
      maxTotalUses: _parseIntNullable(json['maxTotalUses']),
      maxUsesPerCustomer: _parseInt(json['maxUsesPerCustomer'], fallback: 1),
      pointsAwarded: _parseInt(json['pointsAwarded']),
      firstTimeOnly: json['firstTimeOnly'] == true,
      redeemedCount: _parseInt(json['redeemedCount']),
      viewsCount: _parseInt(json['viewsCount']),
      claimsCount: _parseInt(json['claimsCount']),
      translations: translations,
      createdAt: json['createdAt']?.toString(),
      updatedAt: json['updatedAt']?.toString(),
    );
  }
}

class CreateCouponResponse {
  final int success;
  final String message;
  final RestaurantCouponModel? data;

  const CreateCouponResponse({
    required this.success,
    required this.message,
    this.data,
  });

  bool get isSuccess => success == 1;

  factory CreateCouponResponse.fromJson(Map<String, dynamic> json) {
    final rawSuccess = json['success'];
    final successVal = rawSuccess is bool
        ? (rawSuccess ? 1 : 0)
        : (rawSuccess is int
            ? rawSuccess
            : int.tryParse(rawSuccess?.toString() ?? '0') ?? 0);
    final rawData = json['data'];
    return CreateCouponResponse(
      success: successVal,
      message: (json['message'] ?? '').toString(),
      data: rawData is Map<String, dynamic>
          ? RestaurantCouponModel.fromJson(rawData)
          : null,
    );
  }
}

class CouponListCounts {
  final int active;
  final int scheduled;
  final int expiredInactive;
  final int total;

  const CouponListCounts({
    this.active = 0,
    this.scheduled = 0,
    this.expiredInactive = 0,
    this.total = 0,
  });

  factory CouponListCounts.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) {
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v?.toString() ?? '0') ?? 0;
    }

    return CouponListCounts(
      active: parseInt(json['active']),
      scheduled: parseInt(json['scheduled']),
      expiredInactive: parseInt(json['expiredInactive']),
      total: parseInt(json['total']),
    );
  }
}

class CouponPlanSummary {
  final String planName;
  final String planCode;
  final int? couponLimit;
  final int activeCount;
  final int? remainingSlots;

  const CouponPlanSummary({
    this.planName = '',
    this.planCode = '',
    this.couponLimit,
    this.activeCount = 0,
    this.remainingSlots,
  });

  factory CouponPlanSummary.fromJson(Map<String, dynamic> json) {
    int? parseIntNullable(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is num) return v.toInt();
      return int.tryParse(v.toString());
    }

    return CouponPlanSummary(
      planName: (json['planName'] ?? '').toString(),
      planCode: (json['planCode'] ?? '').toString(),
      couponLimit: parseIntNullable(json['couponLimit']),
      activeCount: parseIntNullable(json['activeCount']) ?? 0,
      remainingSlots: parseIntNullable(json['remainingSlots']),
    );
  }
}

class CouponListData {
  final List<RestaurantCouponModel> coupons;
  final CouponListCounts counts;
  final CouponPlanSummary planSummary;

  const CouponListData({
    this.coupons = const [],
    this.counts = const CouponListCounts(),
    this.planSummary = const CouponPlanSummary(),
  });

  factory CouponListData.fromJson(Map<String, dynamic> json) {
    final rawCoupons = json['coupons'];
    final coupons = rawCoupons is List
        ? rawCoupons
            .whereType<Map<String, dynamic>>()
            .map(RestaurantCouponModel.fromJson)
            .toList()
        : const <RestaurantCouponModel>[];

    final rawCounts = json['counts'];
    final rawPlanSummary = json['planSummary'];

    return CouponListData(
      coupons: coupons,
      counts: rawCounts is Map<String, dynamic>
          ? CouponListCounts.fromJson(rawCounts)
          : const CouponListCounts(),
      planSummary: rawPlanSummary is Map<String, dynamic>
          ? CouponPlanSummary.fromJson(rawPlanSummary)
          : const CouponPlanSummary(),
    );
  }
}

class CouponListResponse {
  final int success;
  final String message;
  final CouponListData data;

  const CouponListResponse({
    required this.success,
    required this.message,
    this.data = const CouponListData(),
  });

  bool get isSuccess => success == 1;

  factory CouponListResponse.fromJson(Map<String, dynamic> json) {
    final rawSuccess = json['success'];
    final successVal = rawSuccess is bool
        ? (rawSuccess ? 1 : 0)
        : (rawSuccess is int
            ? rawSuccess
            : int.tryParse(rawSuccess?.toString() ?? '0') ?? 0);
    final rawData = json['data'];
    return CouponListResponse(
      success: successVal,
      message: (json['message'] ?? '').toString(),
      data: rawData is Map<String, dynamic>
          ? CouponListData.fromJson(rawData)
          : const CouponListData(),
    );
  }
}

