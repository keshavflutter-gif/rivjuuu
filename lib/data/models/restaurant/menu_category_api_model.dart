import 'package:equatable/equatable.dart';

class CreateMenuSectionRequest extends Equatable {
  final String sectionName;
  final String description;

  const CreateMenuSectionRequest({
    required this.sectionName,
    required this.description,
  });

  Map<String, dynamic> toJson() {
    return {
      'sectionName': sectionName,
      'description': description,
    };
  }

  @override
  List<Object?> get props => [sectionName, description];
}

class CreateMenuSectionResponse extends Equatable {
  final int success;
  final String message;
  final MenuSectionData? data;

  const CreateMenuSectionResponse({
    required this.success,
    required this.message,
    this.data,
  });

  bool get isSuccess => success == 1 && data != null;

  factory CreateMenuSectionResponse.fromJson(Map<String, dynamic> json) {
    return CreateMenuSectionResponse(
      success: json['success'] is int
          ? json['success'] as int
          : int.tryParse(json['success']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] is Map<String, dynamic>
          ? MenuSectionData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class DeleteMenuSectionResponse extends Equatable {
  final int success;
  final String message;
  final String deletedId;

  const DeleteMenuSectionResponse({
    required this.success,
    required this.message,
    required this.deletedId,
  });

  bool get isSuccess => success == 1;

  factory DeleteMenuSectionResponse.fromJson(Map<String, dynamic> json) {
    return DeleteMenuSectionResponse(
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

class MenuSectionListResponse extends Equatable {
  final int success;
  final String message;
  final List<MenuSectionData> data;

  const MenuSectionListResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  bool get isSuccess => success == 1;

  factory MenuSectionListResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['data'];
    final items = rawList is List
        ? rawList
            .whereType<Map<String, dynamic>>()
            .map(MenuSectionData.fromJson)
            .toList()
        : <MenuSectionData>[];

    return MenuSectionListResponse(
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

class MenuSectionData extends Equatable {
  final String id;
  final String restaurantId;
  final String name;
  final String description;
  final int sortOrder;
  final String status;
  final int itemsCount;

  const MenuSectionData({
    this.id = '',
    this.restaurantId = '',
    this.name = '',
    this.description = '',
    this.sortOrder = 0,
    this.status = 'ACTIVE',
    this.itemsCount = 0,
  });

  factory MenuSectionData.fromJson(Map<String, dynamic> json) {
    return MenuSectionData(
      id: json['id'] as String? ?? '',
      restaurantId: json['restaurantId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      sortOrder: json['sortOrder'] is int
          ? json['sortOrder'] as int
          : int.tryParse(json['sortOrder']?.toString() ?? '0') ?? 0,
      status: json['status'] as String? ?? 'ACTIVE',
      itemsCount: json['itemsCount'] is int
          ? json['itemsCount'] as int
          : int.tryParse(json['itemsCount']?.toString() ?? '0') ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        id,
        restaurantId,
        name,
        description,
        sortOrder,
        status,
        itemsCount,
      ];
}

