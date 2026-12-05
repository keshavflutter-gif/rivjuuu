import 'package:equatable/equatable.dart';

class RestaurantProfileResponse extends Equatable {
  final int success;
  final String message;
  final RestaurantProfileData? data;

  const RestaurantProfileResponse({
    required this.success,
    required this.message,
    this.data,
  });

  bool get isSuccess => success == 1 && data != null;

  factory RestaurantProfileResponse.fromJson(Map<String, dynamic> json) {
    return RestaurantProfileResponse(
      success: json['success'] is int
          ? json['success'] as int
          : int.tryParse(json['success']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] is Map<String, dynamic>
          ? RestaurantProfileData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class RestaurantProfileCategoryRef extends Equatable {
  final String id;
  final String name;
  final String slug;

  const RestaurantProfileCategoryRef({
    this.id = '',
    this.name = '',
    this.slug = '',
  });

  factory RestaurantProfileCategoryRef.fromJson(Map<String, dynamic> json) {
    return RestaurantProfileCategoryRef(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [id, name, slug];
}

class RestaurantProfileImageItem extends Equatable {
  final String id;
  final String imageUrl;
  final bool isPrimary;
  final int sortOrder;

  const RestaurantProfileImageItem({
    this.id = '',
    this.imageUrl = '',
    this.isPrimary = false,
    this.sortOrder = 0,
  });

  factory RestaurantProfileImageItem.fromJson(Map<String, dynamic> json) {
    return RestaurantProfileImageItem(
      id: json['id'] as String? ?? '',
      imageUrl: json['imageUrl'] as String? ?? '',
      isPrimary: json['isPrimary'] as bool? ?? false,
      sortOrder: json['sortOrder'] is int
          ? json['sortOrder'] as int
          : int.tryParse(json['sortOrder']?.toString() ?? '0') ?? 0,
    );
  }

  @override
  List<Object?> get props => [id, imageUrl, isPrimary, sortOrder];
}

class RestaurantCompletenessData extends Equatable {
  final int percentage;
  final String message;
  final List<String> missingFields;

  const RestaurantCompletenessData({
    this.percentage = 0,
    this.message = '',
    this.missingFields = const [],
  });

  factory RestaurantCompletenessData.fromJson(Map<String, dynamic> json) {
    return RestaurantCompletenessData(
      percentage: json['percentage'] is int
          ? json['percentage'] as int
          : int.tryParse(json['percentage']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      missingFields: json['missingFields'] is List
          ? (json['missingFields'] as List).map((e) => e.toString()).toList()
          : const [],
    );
  }

  @override
  List<Object?> get props => [percentage, message, missingFields];
}

class RestaurantProfileData extends Equatable {
  final String id;
  final String restaurantName;
  final String name;
  final String slug;
  final String description;
  final String categoryId;
  final RestaurantProfileCategoryRef? category;
  final List<RestaurantProfileCategoryRef> categories;
  final String address;
  final String addressLine;
  final String city;
  final String postalCode;
  final String countryCode;
  final double? latitude;
  final double? longitude;
  final String phone;
  final String email;
  final String? website;
  final String defaultLanguage;
  final String approvalStatus;
  final String status;
  final String coverImage;
  final String coverImageUrl;
  final String profileImage;
  final String profileImageUrl;
  final List<RestaurantProfileImageItem> images;
  final List<RestaurantProfileImageItem> galleryImages;
  final int imagesCount;
  final RestaurantCompletenessData? completeness;

  const RestaurantProfileData({
    this.id = '',
    this.restaurantName = '',
    this.name = '',
    this.slug = '',
    this.description = '',
    this.categoryId = '',
    this.category,
    this.categories = const [],
    this.address = '',
    this.addressLine = '',
    this.city = '',
    this.postalCode = '',
    this.countryCode = '',
    this.latitude,
    this.longitude,
    this.phone = '',
    this.email = '',
    this.website,
    this.defaultLanguage = 'en',
    this.approvalStatus = 'PENDING',
    this.status = 'ACTIVE',
    this.coverImage = '',
    this.coverImageUrl = '',
    this.profileImage = '',
    this.profileImageUrl = '',
    this.images = const [],
    this.galleryImages = const [],
    this.imagesCount = 0,
    this.completeness,
  });

  static double? _parseDouble(dynamic val) {
    if (val == null) return null;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString());
  }

  factory RestaurantProfileData.fromJson(Map<String, dynamic> json) {
    final catObj = json['category'] is Map<String, dynamic>
        ? RestaurantProfileCategoryRef.fromJson(
            json['category'] as Map<String, dynamic>)
        : null;
    final catsList = json['categories'] is List
        ? (json['categories'] as List)
            .whereType<Map<String, dynamic>>()
            .map(RestaurantProfileCategoryRef.fromJson)
            .toList()
        : const <RestaurantProfileCategoryRef>[];
    final primaryCatName = json['primaryCategory'] as String? ?? '';
    final resolvedCat = catObj ??
        (catsList.isNotEmpty
            ? catsList.first
            : (primaryCatName.isNotEmpty
                ? RestaurantProfileCategoryRef(name: primaryCatName)
                : null));

    return RestaurantProfileData(
      id: json['id'] as String? ?? '',
      restaurantName: (json['restaurantName'] as String?) ??
          (json['name'] as String?) ??
          (json['rawName'] as String?) ??
          '',
      name: (json['name'] as String?) ??
          (json['restaurantName'] as String?) ??
          (json['rawName'] as String?) ??
          '',
      slug: json['slug'] as String? ?? '',
      description: (json['description'] as String?) ??
          (json['rawDescription'] as String?) ??
          '',
      categoryId: (json['categoryId'] as String?) ?? resolvedCat?.id ?? '',
      category: resolvedCat,
      categories: catsList,
      address: (json['address'] as String?) ??
          (json['addressLine'] as String?) ??
          (json['location'] as String?) ??
          '',
      addressLine: (json['addressLine'] as String?) ??
          (json['address'] as String?) ??
          (json['location'] as String?) ??
          '',
      city: json['city'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
      countryCode: json['countryCode'] as String? ?? '',
      latitude: _parseDouble(json['latitude']),
      longitude: _parseDouble(json['longitude']),
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      website: json['website'] as String?,
      defaultLanguage: json['defaultLanguage'] as String? ?? 'en',
      approvalStatus: json['approvalStatus'] as String? ?? 'PENDING',
      status: json['status'] as String? ?? 'ACTIVE',
      coverImage: (json['coverImage'] as String?) ??
          (json['heroImage'] as String?) ??
          '',
      coverImageUrl: (json['coverImageUrl'] as String?) ??
          (json['coverImage'] as String?) ??
          (json['heroImage'] as String?) ??
          '',
      profileImage: (json['profileImage'] as String?) ?? '',
      profileImageUrl: (json['profileImageUrl'] as String?) ??
          (json['profileImage'] as String?) ??
          (json['logoUrl'] as String?) ??
          '',
      images: json['images'] is List
          ? (json['images'] as List)
              .whereType<Map<String, dynamic>>()
              .map(RestaurantProfileImageItem.fromJson)
              .toList()
          : const [],
      galleryImages: json['galleryImages'] is List
          ? (json['galleryImages'] as List)
              .whereType<Map<String, dynamic>>()
              .map(RestaurantProfileImageItem.fromJson)
              .toList()
          : const [],
      imagesCount: json['imagesCount'] is int
          ? json['imagesCount'] as int
          : int.tryParse(json['imagesCount']?.toString() ?? '0') ?? 0,
      completeness: json['completeness'] is Map<String, dynamic>
          ? RestaurantCompletenessData.fromJson(
              json['completeness'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        restaurantName,
        name,
        slug,
        description,
        categoryId,
        category,
        categories,
        address,
        addressLine,
        city,
        postalCode,
        countryCode,
        latitude,
        longitude,
        phone,
        email,
        website,
        defaultLanguage,
        approvalStatus,
        status,
        coverImage,
        coverImageUrl,
        profileImage,
        profileImageUrl,
        images,
        galleryImages,
        imagesCount,
        completeness,
      ];
}

class UpdateRestaurantProfileRequest extends Equatable {
  final String restaurantName;
  final String categoryId;
  final String address;
  final String city;
  final String postalCode;
  final String countryCode;
  final double? latitude;
  final double? longitude;
  final String description;
  final String phone;
  final String coverImage;
  final String profileImage;
  final List<String> images;

  const UpdateRestaurantProfileRequest({
    required this.restaurantName,
    required this.categoryId,
    required this.address,
    this.city = '',
    this.postalCode = '',
    this.countryCode = '',
    this.latitude,
    this.longitude,
    this.description = '',
    this.phone = '',
    this.coverImage = '',
    this.profileImage = '',
    this.images = const [],
  });

  Map<String, dynamic> toJson() {
    return {
      'restaurantName': restaurantName,
      if (categoryId.isNotEmpty) 'categoryId': categoryId,
      'address': address,
      if (city.isNotEmpty) 'city': city,
      if (postalCode.isNotEmpty) 'postalCode': postalCode,
      if (countryCode.isNotEmpty) 'countryCode': countryCode,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      'description': description,
      if (phone.isNotEmpty) 'phone': phone,
      if (coverImage.isNotEmpty) 'coverImage': coverImage,
      if (profileImage.isNotEmpty) 'profileImage': profileImage,
      if (images.isNotEmpty) 'images': images,
    };
  }

  @override
  List<Object?> get props => [
        restaurantName,
        categoryId,
        address,
        city,
        postalCode,
        countryCode,
        latitude,
        longitude,
        description,
        phone,
        coverImage,
        profileImage,
        images,
      ];
}

class DeleteRestaurantImageResponse extends Equatable {
  final int success;
  final String message;
  final String? deletedId;

  const DeleteRestaurantImageResponse({
    required this.success,
    required this.message,
    this.deletedId,
  });

  bool get isSuccess => success == 1;

  factory DeleteRestaurantImageResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    return DeleteRestaurantImageResponse(
      success: json['success'] is int
          ? json['success'] as int
          : int.tryParse(json['success']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      deletedId: data is Map<String, dynamic> ? data['id'] as String? : null,
    );
  }

  @override
  List<Object?> get props => [success, message, deletedId];
}

