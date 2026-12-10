import 'package:equatable/equatable.dart';

class StaticPageTranslation extends Equatable {
  final String locale;
  final String pageTitle;
  final String description;

  const StaticPageTranslation({
    this.locale = 'en',
    this.pageTitle = '',
    this.description = '',
  });

  factory StaticPageTranslation.fromJson(Map<String, dynamic> json) {
    return StaticPageTranslation(
      locale: json['locale']?.toString() ?? 'en',
      pageTitle: json['pageTitle']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
    );
  }

  @override
  List<Object?> get props => [locale, pageTitle, description];
}

class StaticPageData extends Equatable {
  final String id;
  final String key;
  final String type;
  final String typeLabel;
  final String status;
  final String pageTitle;
  final String description;
  final String staticImage;
  final String phone;
  final String email;
  final String location;
  final String version;
  final String effectiveDate;
  final List<StaticPageTranslation> translations;

  const StaticPageData({
    this.id = '',
    this.key = '',
    this.type = '',
    this.typeLabel = '',
    this.status = 'ACTIVE',
    this.pageTitle = '',
    this.description = '',
    this.staticImage = '',
    this.phone = '',
    this.email = '',
    this.location = '',
    this.version = '',
    this.effectiveDate = '',
    this.translations = const [],
  });

  String localizedTitle(String locale) {
    final code = locale.toLowerCase();
    for (final t in translations) {
      if (t.locale.toLowerCase() == code && t.pageTitle.trim().isNotEmpty) {
        return t.pageTitle;
      }
    }
    return pageTitle;
  }

  String localizedDescription(String locale) {
    final code = locale.toLowerCase();
    for (final t in translations) {
      if (t.locale.toLowerCase() == code && t.description.trim().isNotEmpty) {
        return t.description;
      }
    }
    return description;
  }

  factory StaticPageData.fromJson(Map<String, dynamic> json) {
    final rawTranslations = json['translations'];
    final parsedTranslations = rawTranslations is List
        ? rawTranslations
            .whereType<Map<String, dynamic>>()
            .map(StaticPageTranslation.fromJson)
            .toList()
        : <StaticPageTranslation>[];

    return StaticPageData(
      id: json['id']?.toString() ?? '',
      key: json['key']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      typeLabel: json['typeLabel']?.toString() ?? '',
      status: json['status']?.toString() ?? 'ACTIVE',
      pageTitle: json['pageTitle']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      staticImage: json['staticImage']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      location: json['location']?.toString() ?? '',
      version: json['version']?.toString() ?? '',
      effectiveDate: json['effectiveDate']?.toString() ?? '',
      translations: parsedTranslations,
    );
  }

  @override
  List<Object?> get props => [
        id,
        key,
        type,
        typeLabel,
        status,
        pageTitle,
        description,
        staticImage,
        phone,
        email,
        location,
        version,
        effectiveDate,
        translations,
      ];
}

bool _parseSuccessFlag(dynamic value) {
  if (value is bool) return value;
  if (value is int) return value == 1;
  final str = value?.toString().toLowerCase().trim();
  return str == 'true' || str == '1';
}

class StaticPageListResponse extends Equatable {
  final bool success;
  final String message;
  final List<StaticPageData> data;
  final int count;

  const StaticPageListResponse({
    required this.success,
    required this.message,
    required this.data,
    this.count = 0,
  });

  bool get isSuccess => success;

  factory StaticPageListResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final items = rawList is List
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map(StaticPageData.fromJson)
            .toList()
        : <StaticPageData>[];

    return StaticPageListResponse(
      success: _parseSuccessFlag(json['success']),
      message: json['message']?.toString() ?? '',
      data: items,
      count: json['count'] is int
          ? json['count'] as int
          : int.tryParse(json['count']?.toString() ?? '') ?? items.length,
    );
  }

  @override
  List<Object?> get props => [success, message, data, count];
}

class StaticPageDetailResponse extends Equatable {
  final bool success;
  final String message;
  final StaticPageData? data;

  const StaticPageDetailResponse({
    required this.success,
    required this.message,
    this.data,
  });

  bool get isSuccess => success && data != null;

  factory StaticPageDetailResponse.fromJson(Map<String, dynamic> json) {
    return StaticPageDetailResponse(
      success: _parseSuccessFlag(json['success']),
      message: json['message']?.toString() ?? '',
      data: json['data'] is Map<String, dynamic>
          ? StaticPageData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

