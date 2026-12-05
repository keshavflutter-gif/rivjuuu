import 'package:equatable/equatable.dart';

class CreateMenuItemRequest extends Equatable {
  final String itemName;
  final String price;
  final String description;
  final String categoryId;
  final String? filePath;

  const CreateMenuItemRequest({
    required this.itemName,
    required this.price,
    required this.description,
    required this.categoryId,
    this.filePath,
  });

  @override
  List<Object?> get props => [
        itemName,
        price,
        description,
        categoryId,
        filePath,
      ];
}

class CreateMenuItemResponse extends Equatable {
  final int success;
  final String message;
  final MenuItemData? data;

  const CreateMenuItemResponse({
    required this.success,
    required this.message,
    this.data,
  });

  bool get isSuccess => success == 1;

  factory CreateMenuItemResponse.fromJson(Map<String, dynamic> json) {
    return CreateMenuItemResponse(
      success: json['success'] is int
          ? json['success'] as int
          : int.tryParse(json['success']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      data: json['data'] is Map<String, dynamic>
          ? MenuItemData.fromJson(json['data'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [success, message, data];
}

class MenuItemData extends Equatable {
  final String id;
  final String restaurantId;
  final String categoryId;
  final String name;
  final String description;
  final String price;
  final String formattedPrice;
  final String? imageUrl;
  final String status;
  final bool isAvailable;
  final bool isSoldOut;

  const MenuItemData({
    this.id = '',
    this.restaurantId = '',
    this.categoryId = '',
    this.name = '',
    this.description = '',
    this.price = '',
    this.formattedPrice = '',
    this.imageUrl,
    this.status = 'ACTIVE',
    this.isAvailable = true,
    this.isSoldOut = false,
  });

  factory MenuItemData.fromJson(Map<String, dynamic> json) {
    final statusStr = json['status']?.toString() ?? 'ACTIVE';
    final soldOut = json['isSoldOut'] == true;
    final available = json['isAvailable'] is bool
        ? json['isAvailable'] as bool
        : (json['isSoldOut'] is bool
            ? !soldOut
            : statusStr.toUpperCase() != 'INACTIVE');

    return MenuItemData(
      id: json['id']?.toString() ?? '',
      restaurantId: json['restaurantId']?.toString() ?? '',
      categoryId: (json['categoryId'] ?? json['menuSectionId'])?.toString() ?? '',
      name: (json['name'] ?? json['itemName'])?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: (json['priceHuf'] ?? json['price'])?.toString() ?? '',
      formattedPrice: json['formattedPrice']?.toString() ?? '',
      imageUrl: (json['imageUrl'] ?? json['image'] ?? json['fileUrl'] ?? json['file'])
          ?.toString(),
      status: statusStr,
      isAvailable: available,
      isSoldOut: soldOut,
    );
  }

  @override
  List<Object?> get props => [
        id,
        restaurantId,
        categoryId,
        name,
        description,
        price,
        formattedPrice,
        imageUrl,
        status,
        isAvailable,
        isSoldOut,
      ];
}

class MenuItemListResponse extends Equatable {
  final int success;
  final String message;
  final List<MenuItemData> items;

  const MenuItemListResponse({
    required this.success,
    required this.message,
    required this.items,
  });

  bool get isSuccess => success == 1;

  factory MenuItemListResponse.fromJson(Map<String, dynamic> json) {
    final rawData = json['data'];
    List<dynamic> rawItems = const [];
    if (rawData is Map<String, dynamic>) {
      if (rawData['items'] is List) {
        rawItems = rawData['items'] as List<dynamic>;
      } else if (rawData['sections'] is List) {
        final collected = <dynamic>[];
        for (final sec in rawData['sections'] as List<dynamic>) {
          if (sec is Map<String, dynamic> && sec['items'] is List) {
            collected.addAll(sec['items'] as List<dynamic>);
          }
        }
        rawItems = collected;
      }
    } else if (rawData is List) {
      rawItems = rawData;
    }

    final parsedItems = rawItems
        .whereType<Map<String, dynamic>>()
        .map(MenuItemData.fromJson)
        .toList();

    return MenuItemListResponse(
      success: json['success'] is int
          ? json['success'] as int
          : int.tryParse(json['success']?.toString() ?? '0') ?? 0,
      message: json['message'] as String? ?? '',
      items: parsedItems,
    );
  }

  @override
  List<Object?> get props => [success, message, items];
}

class DeleteMenuItemResponse extends Equatable {
  final int success;
  final String message;
  final String deletedId;

  const DeleteMenuItemResponse({
    required this.success,
    required this.message,
    required this.deletedId,
  });

  bool get isSuccess => success == 1;

  factory DeleteMenuItemResponse.fromJson(Map<String, dynamic> json) {
    return DeleteMenuItemResponse(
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

