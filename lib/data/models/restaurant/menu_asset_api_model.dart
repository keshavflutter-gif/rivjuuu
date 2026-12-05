import 'package:equatable/equatable.dart';

class UploadMenuAssetResponse extends Equatable {
  final int success;
  final String message;
  final MenuAssetData? data;

  const UploadMenuAssetResponse({
    required this.success,
    required this.message,
    this.data,
  });

  bool get isSuccess => success == 1;

  factory UploadMenuAssetResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    MenuAssetData? parsedData;
    if (rawData is Map<String, dynamic>) {
      parsedData = MenuAssetData.fromJson(rawData);
    } else if (rawData is List &&
        rawData.isNotEmpty &&
        rawData.first is Map<String, dynamic>) {
      parsedData = MenuAssetData.fromJson(rawData.first as Map<String, dynamic>);
    }

    return UploadMenuAssetResponse(
      success: json['success'] is int
          ? json['success'] as int
          : int.tryParse(json['success']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      data: parsedData,
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class MenuAssetData extends Equatable {
  final String id;
  final String restaurantId;
  final String title;
  final String fileUrl;
  final String fileType;
  final String locale;
  final String approvalStatus;
  final String createdAt;

  const MenuAssetData({
    this.id = '',
    this.restaurantId = '',
    this.title = '',
    this.fileUrl = '',
    this.fileType = 'IMAGE',
    this.locale = 'en',
    this.approvalStatus = 'APPROVED',
    this.createdAt = '',
  });

  bool get isPdf => fileType.toUpperCase() == 'PDF';

  factory MenuAssetData.fromJson(Map<String, dynamic> json) {
    return MenuAssetData(
      id: json['id']?.toString() ?? '',
      restaurantId: json['restaurantId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      fileUrl: json['fileUrl']?.toString() ?? '',
      fileType: json['fileType']?.toString() ?? 'IMAGE',
      locale: json['locale']?.toString() ?? 'en',
      approvalStatus: json['approvalStatus']?.toString() ?? 'APPROVED',
      createdAt: json['createdAt']?.toString() ?? '',
    );
  }

  @override
  List<Object?> get props => [
        id,
        restaurantId,
        title,
        fileUrl,
        fileType,
        locale,
        approvalStatus,
        createdAt,
      ];
}

class DeleteMenuAssetResponse extends Equatable {
  final int success;
  final String message;
  final String deletedId;

  const DeleteMenuAssetResponse({
    required this.success,
    required this.message,
    required this.deletedId,
  });

  bool get isSuccess => success == 1;

  factory DeleteMenuAssetResponse.fromJson(Map<String, dynamic> json) {
    return DeleteMenuAssetResponse(
      success: json['success'] is int
          ? json['success'] as int
          : int.tryParse(json['success']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      deletedId: json['deletedId']?.toString() ?? '',
    );
  }

  @override
  List<Object?> get props => [success, message, deletedId];
}

class MenuAssetListResponse extends Equatable {
  final int success;
  final String message;
  final List<MenuAssetData> data;

  const MenuAssetListResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  bool get isSuccess => success == 1;

  factory MenuAssetListResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final items = rawList is List
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map(MenuAssetData.fromJson)
            .toList()
        : <MenuAssetData>[];

    return MenuAssetListResponse(
      success: json['success'] is int
          ? json['success'] as int
          : int.tryParse(json['success']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      data: items,
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

