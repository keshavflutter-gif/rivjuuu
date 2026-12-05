import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/storage/token_storage_service.dart';
import '../../../core/widgets/app_top_snack_bar.dart';
import '../../../data/models/restaurant/menu_category_api_model.dart';
import '../../../data/models/restaurant/menu_item_api_model.dart';
import '../../../data/repositories/restaurant/menu_asset_repository.dart';
import '../../../data/repositories/restaurant/menu_category_repository.dart';
import '../../../data/repositories/restaurant/menu_item_repository.dart';
import 'restaurant_menu_categories_page.dart';

/// Model representing a single dish/item on the menu
class MenuItemModel {
  final String id;
  final String name;
  final String description;
  final String price;
  final String? imageAsset;
  final String? imagePath;
  final String? imageUrl;
  final String categoryId;
  final bool isAvailable;

  const MenuItemModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.imageAsset,
    this.imagePath,
    this.imageUrl,
    required this.categoryId,
    this.isAvailable = true,
  });

  MenuItemModel copyWith({
    String? id,
    String? name,
    String? description,
    String? price,
    String? imageAsset,
    String? imagePath,
    String? imageUrl,
    String? categoryId,
    bool? isAvailable,
  }) {
    return MenuItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageAsset: imageAsset ?? this.imageAsset,
      imagePath: imagePath ?? this.imagePath,
      imageUrl: imageUrl ?? this.imageUrl,
      categoryId: categoryId ?? this.categoryId,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}

/// Model representing a category of items (e.g. Main dishes, Desserts)
class MenuCategoryModel {
  final String id;
  final String name;
  final String description;

  const MenuCategoryModel({
    required this.id,
    required this.name,
    this.description = '',
  });
}

/// Model representing uploaded menu files/photos
class MenuFileModel {
  final String id;
  final String title;
  final String subtitle;
  final bool isPdf;
  final String? imageAsset;
  final String? filePath;
  final String? fileUrl;

  const MenuFileModel({
    required this.id,
    required this.title,
    required this.subtitle,
    this.isPdf = false,
    this.imageAsset,
    this.filePath,
    this.fileUrl,
  });
}

/// Restaurant Menu Management screen matching [menu-manage.html]
class RestaurantMenuManagePage extends StatefulWidget {
  final MenuCategoryRepository? menuCategoryRepository;
  final MenuItemRepository? menuItemRepository;
  final MenuAssetRepository? menuAssetRepository;
  final Future<String?> Function()? pickMenuAssetFile;

  const RestaurantMenuManagePage({
    super.key,
    this.menuCategoryRepository,
    this.menuItemRepository,
    this.menuAssetRepository,
    this.pickMenuAssetFile,
  });

  @override
  State<RestaurantMenuManagePage> createState() =>
      _RestaurantMenuManagePageState();
}

class _RestaurantMenuManagePageState extends State<RestaurantMenuManagePage> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _photosSectionKey = GlobalKey();

  int _selectedChipIndex = 0; // 0: Categories, 1: Menu items, 2: Photos & PDF

  late final MenuCategoryRepository _menuCategoryRepository;
  late final MenuItemRepository _menuItemRepository;
  late final MenuAssetRepository _menuAssetRepository;
  late List<MenuCategoryModel> _categories;
  late List<MenuItemModel> _menuItems;
  late List<MenuFileModel> _menuFiles;
  final Map<String, int> _apiItemCountsByCategoryId = {};
  bool _isLoadingCategories = false;
  bool _isLoadingMenuItems = false;
  bool _isLoadingAssets = false;
  bool _isUploadingAsset = false;
  final Set<String> _updatingAssetIds = {};

  @override
  void initState() {
    super.initState();
    _menuCategoryRepository =
        widget.menuCategoryRepository ?? DefaultMenuCategoryRepository();
    _menuItemRepository =
        widget.menuItemRepository ?? DefaultMenuItemRepository();
    _menuAssetRepository =
        widget.menuAssetRepository ?? DefaultMenuAssetRepository();
    _categories = [];

    _menuItems = [];

    _menuFiles = [];
    _loadCategories();
    _loadMenuItems();
    _loadMenuAssets();
  }

  String _assetExtLabel(String fileUrl, bool isPdf) {
    if (isPdf) return 'PDF';
    final clean = fileUrl.split('?').first.trim();
    if (clean.contains('.')) {
      final ext = clean.split('.').last.toUpperCase();
      if (ext.isNotEmpty && ext.length <= 5) return ext;
    }
    return 'IMAGE';
  }

  Future<void> _loadMenuAssets() async {
    if (_isLoadingAssets) return;
    try {
      final storage = await TokenStorageService.getInstance();
      final token = await storage.getAccessToken();
      if (token == null || token.trim().isEmpty) return;

      if (mounted) {
        setState(() => _isLoadingAssets = true);
      }

      final res = await _menuAssetRepository.getMenuAssets(authToken: token);
      if (!mounted) return;

      setState(() {
        _menuFiles = res.data
            .map(
              (asset) => MenuFileModel(
                id: asset.id,
                title: asset.title.isNotEmpty ? asset.title : 'Menu asset',
                subtitle:
                    '${_assetExtLabel(asset.fileUrl, asset.isPdf)} · uploaded',
                isPdf: asset.isPdf,
                fileUrl: asset.fileUrl,
              ),
            )
            .toList();
        _isLoadingAssets = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingAssets = false);
      showTopSnackBar(
        context,
        message: e.toString(),
        isSuccess: false,
      );
    }
  }

  Future<void> _loadMenuItems() async {
    if (_isLoadingMenuItems) return;
    try {
      final storage = await TokenStorageService.getInstance();
      final token = await storage.getAccessToken();
      if (token == null || token.trim().isEmpty) return;

      if (mounted) {
        setState(() => _isLoadingMenuItems = true);
      }

      final res = await _menuItemRepository.getMenuItems(authToken: token);
      if (!mounted) return;

      setState(() {
        _menuItems = res.items
            .map(
              (item) => MenuItemModel(
                id: item.id,
                name: item.name,
                description: item.description,
                price: item.formattedPrice.isNotEmpty
                    ? item.formattedPrice
                    : (item.price.isNotEmpty ? '${item.price} HUF' : '0 HUF'),
                categoryId: item.categoryId,
                imageUrl: item.imageUrl,
                isAvailable: item.isAvailable &&
                    !item.isSoldOut &&
                    item.status.toUpperCase() != 'INACTIVE',
              ),
            )
            .toList();
        _isLoadingMenuItems = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingMenuItems = false);
      showTopSnackBar(
        context,
        message: e.toString(),
        isSuccess: false,
      );
    }
  }

  Future<void> _loadCategories() async {
    if (_isLoadingCategories) return;
    try {
      final storage = await TokenStorageService.getInstance();
      final token = await storage.getAccessToken();
      if (token == null || token.trim().isEmpty) return;

      if (mounted) {
        setState(() => _isLoadingCategories = true);
      }

      final res = await _menuCategoryRepository.getMenuSections(
        authToken: token,
      );
      if (!mounted) return;

      final sections = List<MenuSectionData>.from(res.data)
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

      setState(() {
        _categories = sections
            .map(
              (s) => MenuCategoryModel(
                id: s.id,
                name: s.name,
                description: s.description,
              ),
            )
            .toList();
        _apiItemCountsByCategoryId
          ..clear()
          ..addEntries(sections.map((s) => MapEntry(s.id, s.itemsCount)));
        _isLoadingCategories = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoadingCategories = false);
      showTopSnackBar(
        context,
        message: e.toString(),
        isSuccess: false,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onChipSelected(int index) {
    HapticFeedback.selectionClick();
    if (_selectedChipIndex == index) return;
    setState(() {
      _selectedChipIndex = index;
    });
    if (index == 0) {
      _loadCategories();
    } else if (index == 1) {
      _loadMenuItems();
    } else if (index == 2) {
      _loadMenuAssets();
    }
  }

  Map<String, int> _itemCountsByCategory() {
    final counts = <String, int>{..._apiItemCountsByCategoryId};
    final localCounts = <String, int>{};
    for (final item in _menuItems) {
      localCounts[item.categoryId] = (localCounts[item.categoryId] ?? 0) + 1;
    }
    counts.addAll(localCounts);
    return counts;
  }

  void _openEditCategorySheet(MenuCategoryModel existing) {
    HapticFeedback.selectionClick();
    final bottomNavPadding = MediaQuery.viewPaddingOf(context).bottom;
    final catCtrl = TextEditingController(text: existing.name);
    final descCtrl = TextEditingController(
      text: existing.description.isNotEmpty ? existing.description : existing.name,
    );
    String? nameError;
    String? errorText;
    bool isSaving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final viewInset = MediaQuery.viewInsetsOf(ctx).bottom;
            final bottomPad =
                (viewInset > bottomNavPadding ? viewInset : bottomNavPadding) +
                    20;
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: bottomPad,
                ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Edit category',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        GestureDetector(
                          onTap: isSaving ? null : () => Navigator.pop(ctx),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: AppColors.cream,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildInputLabel('Category name'),
                    const SizedBox(height: 6),
                    _buildTextField(
                      catCtrl,
                      'e.g. Appetizers, Starters, Wines',
                      errorText: nameError,
                      onChanged: (_) {
                        if (nameError != null) {
                          setSheetState(() => nameError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    _buildInputLabel('Description'),
                    const SizedBox(height: 6),
                    _buildTextField(
                      descCtrl,
                      'e.g. Desserts, Sweet treats',
                      keyboardType: TextInputType.multiline,
                      minLines: 2,
                      maxLines: 4,
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        errorText!,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isSaving
                            ? null
                            : () async {
                                final name = catCtrl.text.trim();
                                if (name.isEmpty) {
                                  setSheetState(
                                    () =>
                                        nameError = 'Category name is required',
                                  );
                                  return;
                                }
                                final desc = descCtrl.text.trim();
                                final effectiveDesc =
                                    desc.isNotEmpty ? desc : name;

                                setSheetState(() {
                                  isSaving = true;
                                  errorText = null;
                                });

                                try {
                                  final storage =
                                      await TokenStorageService.getInstance();
                                  final token =
                                      await storage.getAccessToken();

                                  if (token != null &&
                                      token.trim().isNotEmpty) {
                                    final res = await _menuCategoryRepository
                                        .updateMenuSection(
                                      authToken: token,
                                      sectionId: existing.id,
                                      request: CreateMenuSectionRequest(
                                        sectionName: name,
                                        description: effectiveDesc,
                                      ),
                                    );
                                    if (!mounted) return;
                                    final updated = res.data;
                                    setState(() {
                                      final idx = _categories.indexWhere(
                                        (c) => c.id == existing.id,
                                      );
                                      if (idx != -1) {
                                        _categories[idx] = MenuCategoryModel(
                                          id: existing.id,
                                          name: (updated?.name.isNotEmpty ??
                                                  false)
                                              ? updated!.name
                                              : name,
                                          description: (updated
                                                      ?.description
                                                      .isNotEmpty ??
                                                  false)
                                              ? updated!.description
                                              : effectiveDesc,
                                        );
                                      }
                                    });
                                    if (ctx.mounted) Navigator.pop(ctx);
                                    HapticFeedback.mediumImpact();
                                    showTopSnackBar(
                                      context,
                                      message: res.message.isNotEmpty
                                          ? res.message
                                          : 'Menu section updated successfully',
                                      isSuccess: true,
                                    );
                                  } else {
                                    setState(() {
                                      final idx = _categories.indexWhere(
                                        (c) => c.id == existing.id,
                                      );
                                      if (idx != -1) {
                                        _categories[idx] = MenuCategoryModel(
                                          id: existing.id,
                                          name: name,
                                          description: effectiveDesc,
                                        );
                                      }
                                    });
                                    if (ctx.mounted) Navigator.pop(ctx);
                                    HapticFeedback.mediumImpact();
                                  }
                                } catch (e) {
                                  if (sheetCtx.mounted) {
                                    setSheetState(() {
                                      isSaving = false;
                                      errorText = e.toString();
                                    });
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.coral,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'Save changes',
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteCategory(MenuCategoryModel category) {
    HapticFeedback.lightImpact();
    final itemCount = _itemCountsByCategory()[category.id] ?? 0;

    bool isDeleting = false;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dCtx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            'Delete category?',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          content: Text(
            itemCount > 0
                ? '"${category.name}" currently has $itemCount item${itemCount == 1 ? '' : 's'}. Deleting it will remove this category from your menu list.'
                : 'Are you sure you want to delete "${category.name}"?',
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              color: AppColors.text,
            ),
          ),
          actions: [
            TextButton(
              onPressed: isDeleting ? null : () => Navigator.pop(dialogCtx),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: isDeleting
                  ? null
                  : () async {
                      setDialogState(() => isDeleting = true);
                      try {
                        final storage =
                            await TokenStorageService.getInstance();
                        final token = await storage.getAccessToken();

                        if (token != null && token.trim().isNotEmpty) {
                          final res =
                              await _menuCategoryRepository.deleteMenuSection(
                            authToken: token,
                            sectionId: category.id,
                          );
                          if (!mounted) return;
                          setState(() {
                            _categories.removeWhere((c) => c.id == category.id);
                            _menuItems.removeWhere(
                              (it) => it.categoryId == category.id,
                            );
                            _apiItemCountsByCategoryId.remove(category.id);
                          });
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                          HapticFeedback.mediumImpact();
                          showTopSnackBar(
                            context,
                            message: res.message.isNotEmpty
                                ? res.message
                                : 'Menu section and its items deleted successfully',
                            isSuccess: true,
                          );
                        } else {
                          setState(() {
                            _categories.removeWhere((c) => c.id == category.id);
                            _menuItems.removeWhere(
                              (it) => it.categoryId == category.id,
                            );
                            _apiItemCountsByCategoryId.remove(category.id);
                          });
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                          HapticFeedback.mediumImpact();
                        }
                      } catch (e) {
                        if (dCtx.mounted) {
                          setDialogState(() => isDeleting = false);
                        }
                        if (mounted) {
                          showTopSnackBar(
                            context,
                            message: e.toString(),
                            isSuccess: false,
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: isDeleting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Delete',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddMenuItemSheet({MenuItemModel? itemToEdit}) {
    HapticFeedback.selectionClick();
    final bottomNavPadding = MediaQuery.viewPaddingOf(context).bottom;
    final nameCtrl = TextEditingController(text: itemToEdit?.name ?? '');
    final descCtrl = TextEditingController(text: itemToEdit?.description ?? '');
    final priceCtrl = TextEditingController(
      text: itemToEdit?.price.replaceAll(' HUF', '') ?? '',
    );
    String? selectedCatId =
        itemToEdit != null && _categories.any((c) => c.id == itemToEdit.categoryId)
            ? itemToEdit.categoryId
            : null;
    String? selectedFilePath = itemToEdit?.imagePath;
    String? categoryError;
    String? nameError;
    String? descError;
    String? priceError;
    String? errorText;
    bool isSaving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final viewInset = MediaQuery.viewInsetsOf(ctx).bottom;
            final bottomPad =
                (viewInset > bottomNavPadding ? viewInset : bottomNavPadding) +
                    20;
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: bottomPad,
                ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          itemToEdit == null ? 'Add menu item' : 'Edit menu item',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        GestureDetector(
                          onTap: isSaving ? null : () => Navigator.pop(ctx),
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: const BoxDecoration(
                              color: AppColors.cream,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 20,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Category',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_categories.isEmpty)
                      Text(
                        'No categories available. Please create a category first.',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: const Color(0xFFDC2626),
                        ),
                      )
                    else
                      DropdownButtonFormField<String>(
                        initialValue: selectedCatId,
                        isExpanded: true,
                        hint: Text(
                          'Select Category',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: AppColors.text.withValues(alpha: 0.5),
                          ),
                        ),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.navy,
                        ),
                        dropdownColor: Colors.white,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.navy,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          errorText: categoryError,
                          errorStyle: GoogleFonts.poppins(
                            fontSize: 12,
                            color: const Color(0xFFDC2626),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 13,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.line),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: AppColors.line),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: AppColors.coral,
                              width: 1.5,
                            ),
                          ),
                          errorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFFDC2626),
                            ),
                          ),
                          focusedErrorBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(
                              color: Color(0xFFDC2626),
                              width: 1.5,
                            ),
                          ),
                        ),
                        items: _categories
                            .map(
                              (cat) => DropdownMenuItem<String>(
                                value: cat.id,
                                child: Text(cat.name),
                              ),
                            )
                            .toList(),
                        onChanged: isSaving
                            ? null
                            : (val) => setSheetState(() {
                                  selectedCatId = val;
                                  categoryError = null;
                                }),
                      ),
                    const SizedBox(height: 14),
                    _buildInputLabel('Item name'),
                    const SizedBox(height: 6),
                    _buildTextField(
                      nameCtrl,
                      'e.g. Cacio e pepe',
                      errorText: nameError,
                      onChanged: (_) {
                        if (nameError != null) {
                          setSheetState(() => nameError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    _buildInputLabel('Description'),
                    const SizedBox(height: 6),
                    _buildTextField(
                      descCtrl,
                      'e.g. Tonnarelli, pecorino romano, black pepper',
                      keyboardType: TextInputType.multiline,
                      minLines: 3,
                      maxLines: 4,
                      errorText: descError,
                      onChanged: (_) {
                        if (descError != null) {
                          setSheetState(() => descError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    _buildInputLabel('Price (HUF)'),
                    const SizedBox(height: 6),
                    _buildTextField(
                      priceCtrl,
                      'e.g. 3,900',
                      keyboardType: TextInputType.number,
                      errorText: priceError,
                      onChanged: (_) {
                        if (priceError != null) {
                          setSheetState(() => priceError = null);
                        }
                      },
                    ),
                    const SizedBox(height: 14),
                    _buildInputLabel('Item photo (optional)'),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: isSaving
                          ? null
                          : () async {
                              final file = await FilePicker.pickFile(
                                type: FileType.image,
                              );
                              final path = file?.path;
                              if (path != null && path.trim().isNotEmpty) {
                                setSheetState(() => selectedFilePath = path);
                              }
                            },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.cream,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.image_outlined,
                              size: 20,
                              color: AppColors.navy,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                selectedFilePath != null
                                    ? selectedFilePath!
                                        .split(RegExp(r'[/\\]'))
                                        .last
                                    : (itemToEdit?.imageUrl != null
                                        ? 'Choose new image (optional)'
                                        : 'Choose dish image'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: selectedFilePath != null
                                      ? AppColors.navy
                                      : AppColors.muted,
                                ),
                              ),
                            ),
                            if (selectedFilePath != null)
                              GestureDetector(
                                onTap: isSaving
                                    ? null
                                    : () => setSheetState(
                                          () => selectedFilePath = null,
                                        ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: AppColors.muted,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (errorText != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        errorText!,
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: const Color(0xFFDC2626),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isSaving
                            ? null
                            : () async {
                                final name = nameCtrl.text.trim();
                                final desc = descCtrl.text.trim();
                                final priceStr = priceCtrl.text.trim();

                                final nextCatErr = (selectedCatId == null ||
                                        selectedCatId!.isEmpty)
                                    ? 'Please select a category'
                                    : null;
                                final nextNameErr = name.isEmpty
                                    ? 'Item name is required'
                                    : null;
                                final nextPriceErr = priceStr.isEmpty
                                    ? 'Price is required'
                                    : null;

                                if (nextCatErr != null ||
                                    nextNameErr != null ||
                                    nextPriceErr != null) {
                                  setSheetState(() {
                                    categoryError = nextCatErr;
                                    nameError = nextNameErr;
                                    priceError = nextPriceErr;
                                  });
                                  return;
                                }
                                final chosenCatId = selectedCatId!;
                                final formattedPrice = priceStr.endsWith('HUF')
                                    ? priceStr
                                    : '$priceStr HUF';
                                final apiPrice = priceStr
                                    .replaceAll(
                                      RegExp(r'HUF', caseSensitive: false),
                                      '',
                                    )
                                    .replaceAll(',', '')
                                    .trim();

                                setSheetState(() {
                                  isSaving = true;
                                  errorText = null;
                                });

                                try {
                                  final storage =
                                      await TokenStorageService.getInstance();
                                  final token =
                                      await storage.getAccessToken();
                                  final request = CreateMenuItemRequest(
                                    itemName: name,
                                    price:
                                        apiPrice.isNotEmpty ? apiPrice : '0',
                                    description: desc,
                                    categoryId: chosenCatId,
                                    filePath: selectedFilePath,
                                  );

                                  if (itemToEdit != null) {
                                    if (token != null &&
                                        token.trim().isNotEmpty) {
                                      final res = await _menuItemRepository
                                          .updateMenuItem(
                                        authToken: token,
                                        itemId: itemToEdit.id,
                                        request: request,
                                      );
                                      if (!mounted) return;
                                      final updated = res.data;
                                      setState(() {
                                        final idx = _menuItems.indexWhere(
                                            (it) => it.id == itemToEdit.id);
                                        if (idx != -1) {
                                          _menuItems[idx] =
                                              itemToEdit.copyWith(
                                            name: (updated?.name.isNotEmpty ??
                                                    false)
                                                ? updated!.name
                                                : name,
                                            description: (updated
                                                        ?.description
                                                        .isNotEmpty ??
                                                    false)
                                                ? updated!.description
                                                : desc,
                                            price: (updated
                                                        ?.formattedPrice
                                                        .isNotEmpty ??
                                                    false)
                                                ? updated!.formattedPrice
                                                : formattedPrice,
                                            categoryId: (updated
                                                        ?.categoryId
                                                        .isNotEmpty ??
                                                    false)
                                                ? updated!.categoryId
                                                : chosenCatId,
                                            imagePath: selectedFilePath,
                                            imageUrl: updated?.imageUrl ??
                                                itemToEdit.imageUrl,
                                          );
                                        }
                                      });
                                      if (ctx.mounted) Navigator.pop(ctx);
                                      HapticFeedback.mediumImpact();
                                      showTopSnackBar(
                                        context,
                                        message: res.message.isNotEmpty
                                            ? res.message
                                            : 'Menu item updated successfully',
                                        isSuccess: true,
                                      );
                                    } else {
                                      setState(() {
                                        final idx = _menuItems.indexWhere(
                                            (it) => it.id == itemToEdit.id);
                                        if (idx != -1) {
                                          _menuItems[idx] =
                                              itemToEdit.copyWith(
                                            name: name,
                                            description: desc,
                                            price: formattedPrice,
                                            categoryId: chosenCatId,
                                            imagePath: selectedFilePath,
                                          );
                                        }
                                      });
                                      if (ctx.mounted) Navigator.pop(ctx);
                                      HapticFeedback.mediumImpact();
                                    }
                                    return;
                                  }

                                  if (token != null &&
                                      token.trim().isNotEmpty) {
                                    final res = await _menuItemRepository
                                        .createMenuItem(
                                      authToken: token,
                                      request: request,
                                    );
                                    if (!mounted) return;
                                    final created = res.data;
                                    setState(() {
                                      _menuItems.add(
                                        MenuItemModel(
                                          id: (created?.id.isNotEmpty ?? false)
                                              ? created!.id
                                              : DateTime.now()
                                                  .millisecondsSinceEpoch
                                                  .toString(),
                                          name: (created?.name.isNotEmpty ??
                                                  false)
                                              ? created!.name
                                              : name,
                                          description: (created
                                                      ?.description
                                                      .isNotEmpty ??
                                                  false)
                                              ? created!.description
                                              : desc,
                                          price: formattedPrice,
                                          categoryId: (created
                                                      ?.categoryId
                                                      .isNotEmpty ??
                                                  false)
                                              ? created!.categoryId
                                              : chosenCatId,
                                          imagePath: selectedFilePath,
                                          imageUrl: created?.imageUrl,
                                        ),
                                      );
                                    });
                                    if (ctx.mounted) Navigator.pop(ctx);
                                    HapticFeedback.mediumImpact();
                                    showTopSnackBar(
                                      context,
                                      message: res.message.isNotEmpty
                                          ? res.message
                                          : 'Menu item created successfully',
                                      isSuccess: true,
                                    );
                                  } else {
                                    setState(() {
                                      _menuItems.add(
                                        MenuItemModel(
                                          id: DateTime.now()
                                              .millisecondsSinceEpoch
                                              .toString(),
                                          name: name,
                                          description: desc,
                                          price: formattedPrice,
                                          categoryId: chosenCatId,
                                          imagePath: selectedFilePath,
                                        ),
                                      );
                                    });
                                    if (ctx.mounted) Navigator.pop(ctx);
                                    HapticFeedback.mediumImpact();
                                  }
                                } catch (e) {
                                  if (sheetCtx.mounted) {
                                    setSheetState(() {
                                      isSaving = false;
                                      errorText = e.toString();
                                    });
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.coral,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: isSaving
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                itemToEdit == null
                                    ? 'Add item'
                                    : 'Save changes',
                                style: GoogleFonts.poppins(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              ),
            );
          },
        );
      },
    );
  }

  void _openAddCategorySheet() {
    HapticFeedback.selectionClick();
    final bottomNavPadding = MediaQuery.viewPaddingOf(context).bottom;
    final catCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    String? nameError;
    bool isSaving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            final viewInset = MediaQuery.viewInsetsOf(sheetCtx).bottom;
            final bottomPad =
                (viewInset > bottomNavPadding ? viewInset : bottomNavPadding) +
                    20;
            return SafeArea(
              top: false,
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 20,
                  bottom: bottomPad,
                ),
                child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Add category',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                      GestureDetector(
                        onTap: isSaving ? null : () => Navigator.pop(ctx),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: const BoxDecoration(
                            color: AppColors.cream,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 20,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildInputLabel('Category name'),
                  const SizedBox(height: 6),
                  _buildTextField(
                    catCtrl,
                    'e.g. Appetizers, Starters, Wines',
                    errorText: nameError,
                    onChanged: (_) {
                      if (nameError != null) {
                        setSheetState(() => nameError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 14),
                  _buildInputLabel('Description'),
                  const SizedBox(height: 6),
                  _buildTextField(descCtrl, 'e.g. Desserts, Sweet treats'),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: isSaving
                          ? null
                          : () async {
                              final name = catCtrl.text.trim();
                              if (name.isEmpty) {
                                setSheetState(
                                  () => nameError = 'Category name is required',
                                );
                                return;
                              }
                              final desc = descCtrl.text.trim();
                              final effectiveDesc =
                                  desc.isNotEmpty ? desc : name;

                              setSheetState(() => isSaving = true);
                              try {
                                final storage =
                                    await TokenStorageService.getInstance();
                                final token = await storage.getAccessToken();

                                if (token != null && token.trim().isNotEmpty) {
                                  final res = await _menuCategoryRepository
                                      .createMenuSection(
                                    authToken: token,
                                    request: CreateMenuSectionRequest(
                                      sectionName: name,
                                      description: effectiveDesc,
                                    ),
                                  );
                                  if (!mounted) return;
                                  final created = res.data!;
                                  setState(() {
                                    _categories.add(
                                      MenuCategoryModel(
                                        id: created.id,
                                        name: created.name.isNotEmpty
                                            ? created.name
                                            : name,
                                      ),
                                    );
                                  });
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  showTopSnackBar(
                                    context,
                                    message: res.message.isNotEmpty
                                        ? res.message
                                        : 'Menu section created successfully',
                                    isSuccess: true,
                                  );
                                } else {
                                  if (!mounted) return;
                                  final id =
                                      'cat_${DateTime.now().millisecondsSinceEpoch}';
                                  setState(() {
                                    _categories.add(
                                      MenuCategoryModel(id: id, name: name),
                                    );
                                  });
                                  if (ctx.mounted) Navigator.pop(ctx);
                                }
                                HapticFeedback.mediumImpact();
                              } catch (e) {
                                if (ctx.mounted) {
                                  setSheetState(() => isSaving = false);
                                }
                                if (mounted) {
                                  showTopSnackBar(
                                    context,
                                    message: e.toString(),
                                    isSuccess: false,
                                  );
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.coral,
                        disabledBackgroundColor:
                            AppColors.coral.withValues(alpha: 0.85),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: isSaving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : Text(
                              'Create category',
                              style: GoogleFonts.poppins(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
              ),
            );
          },
        );
      },
    );
  }

  void _openItemMoreSheet(MenuItemModel item) {
    HapticFeedback.selectionClick();
    bool isTogglingSoldOut = false;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                          Text(
                            item.price,
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.navy,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(color: AppColors.line),
                    ListTile(
                      leading: isTogglingSoldOut
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: AppColors.coral,
                              ),
                            )
                          : Icon(
                              item.isAvailable
                                  ? Icons.pause_circle_outline_rounded
                                  : Icons.play_circle_outline_rounded,
                              color: AppColors.navy,
                            ),
                      title: Text(
                        item.isAvailable
                            ? 'Mark as sold out / unavailable'
                            : 'Mark as available',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.navy,
                        ),
                      ),
                      onTap: isTogglingSoldOut
                          ? null
                          : () async {
                              setSheetState(() => isTogglingSoldOut = true);
                              try {
                                final storage =
                                    await TokenStorageService.getInstance();
                                final token = await storage.getAccessToken();

                                if (token != null && token.trim().isNotEmpty) {
                                  final res = await _menuItemRepository
                                      .toggleMenuItemSoldOut(
                                    authToken: token,
                                    itemId: item.id,
                                  );
                                  if (!mounted) return;
                                  final updated = res.data;
                                  final nextAvailable = updated != null
                                      ? (updated.isAvailable &&
                                          !updated.isSoldOut)
                                      : !item.isAvailable;
                                  setState(() {
                                    final idx = _menuItems.indexWhere(
                                        (it) => it.id == item.id);
                                    if (idx != -1) {
                                      _menuItems[idx] = item.copyWith(
                                        isAvailable: nextAvailable,
                                      );
                                    }
                                  });
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  HapticFeedback.mediumImpact();
                                  showTopSnackBar(
                                    context,
                                    message: res.message.isNotEmpty
                                        ? res.message
                                        : (nextAvailable
                                            ? 'Menu item marked as available'
                                            : 'Menu item marked as not available'),
                                    isSuccess: true,
                                  );
                                } else {
                                  setState(() {
                                    final idx = _menuItems.indexWhere(
                                        (it) => it.id == item.id);
                                    if (idx != -1) {
                                      _menuItems[idx] = item.copyWith(
                                        isAvailable: !item.isAvailable,
                                      );
                                    }
                                  });
                                  if (ctx.mounted) Navigator.pop(ctx);
                                  HapticFeedback.mediumImpact();
                                }
                              } catch (e) {
                                if (sheetCtx.mounted) {
                                  setSheetState(
                                      () => isTogglingSoldOut = false);
                                }
                                if (mounted) {
                                  showTopSnackBar(
                                    context,
                                    message: e.toString(),
                                    isSuccess: false,
                                  );
                                }
                              }
                            },
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.edit_outlined,
                        color: AppColors.navy,
                      ),
                      title: Text(
                        'Edit item',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: AppColors.navy,
                        ),
                      ),
                      onTap: isTogglingSoldOut
                          ? null
                          : () {
                              Navigator.pop(ctx);
                              _openAddMenuItemSheet(itemToEdit: item);
                            },
                    ),
                    ListTile(
                      leading: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFFE552E),
                      ),
                      title: Text(
                        'Delete item',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFFFE552E),
                        ),
                      ),
                      onTap: isTogglingSoldOut
                          ? null
                          : () {
                              Navigator.pop(ctx);
                              _confirmDeleteMenuItem(item);
                            },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _confirmDeleteMenuItem(MenuItemModel item) {
    HapticFeedback.lightImpact();
    bool isDeleting = false;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dCtx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            'Delete menu item?',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${item.name}"?',
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              color: AppColors.text,
            ),
          ),
          actions: [
            TextButton(
              onPressed: isDeleting ? null : () => Navigator.pop(dialogCtx),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: isDeleting
                  ? null
                  : () async {
                      setDialogState(() => isDeleting = true);
                      try {
                        final storage =
                            await TokenStorageService.getInstance();
                        final token = await storage.getAccessToken();

                        if (token != null && token.trim().isNotEmpty) {
                          final res = await _menuItemRepository.deleteMenuItem(
                            authToken: token,
                            itemId: item.id,
                          );
                          if (!mounted) return;
                          setState(() {
                            _menuItems.removeWhere((it) => it.id == item.id);
                          });
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                          HapticFeedback.mediumImpact();
                          showTopSnackBar(
                            context,
                            message: res.message.isNotEmpty
                                ? res.message
                                : 'Menu item deleted successfully',
                            isSuccess: true,
                          );
                        } else {
                          setState(() {
                            _menuItems.removeWhere((it) => it.id == item.id);
                          });
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                          HapticFeedback.mediumImpact();
                        }
                      } catch (e) {
                        if (dCtx.mounted) {
                          setDialogState(() => isDeleting = false);
                        }
                        if (mounted) {
                          showTopSnackBar(
                            context,
                            message: e.toString(),
                            isSuccess: false,
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: isDeleting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Delete',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<String?> _pickAssetPath() async {
    if (widget.pickMenuAssetFile != null) {
      return widget.pickMenuAssetFile!();
    }
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
    );
    return picked?.path;
  }

  Future<void> _uploadMenuAsset() async {
    if (_isUploadingAsset) return;
    HapticFeedback.selectionClick();

    final path = await _pickAssetPath();

    if (path == null || path.trim().isEmpty) return;

    final fileName = path.split(RegExp(r'[/\\]')).last;
    final ext = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : 'jpg';
    final fallbackTitle = fileName.contains('.')
        ? fileName.substring(0, fileName.lastIndexOf('.'))
        : fileName;

    setState(() => _isUploadingAsset = true);

    try {
      final storage = await TokenStorageService.getInstance();
      final token = await storage.getAccessToken();

      if (token != null && token.trim().isNotEmpty) {
        final res = await _menuAssetRepository.uploadMenuAsset(
          authToken: token,
          filePath: path,
        );
        if (!mounted) return;
        final asset = res.data;
        final isPdf = (asset?.isPdf ?? false) || ext == 'pdf';
        final typeLabel = isPdf ? 'PDF' : ext.toUpperCase();
        setState(() {
          _menuFiles.add(
            MenuFileModel(
              id: (asset?.id.isNotEmpty ?? false)
                  ? asset!.id
                  : 'f_${DateTime.now().millisecondsSinceEpoch}',
              title: (asset?.title.isNotEmpty ?? false)
                  ? asset!.title
                  : fallbackTitle,
              subtitle: '$typeLabel · uploaded',
              isPdf: isPdf,
              filePath: path,
              fileUrl: asset?.fileUrl,
            ),
          );
          _isUploadingAsset = false;
        });
        HapticFeedback.mediumImpact();
        showTopSnackBar(
          context,
          message: res.message.isNotEmpty
              ? res.message
              : 'Menu asset uploaded successfully',
          isSuccess: true,
        );
      } else {
        final isPdf = ext == 'pdf';
        final typeLabel = isPdf ? 'PDF' : ext.toUpperCase();
        setState(() {
          _menuFiles.add(
            MenuFileModel(
              id: 'f_${DateTime.now().millisecondsSinceEpoch}',
              title: fallbackTitle,
              subtitle: '$typeLabel · uploaded',
              isPdf: isPdf,
              filePath: path,
            ),
          );
          _isUploadingAsset = false;
        });
        HapticFeedback.mediumImpact();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploadingAsset = false);
      showTopSnackBar(
        context,
        message: e.toString(),
        isSuccess: false,
      );
    }
  }

  void _deleteFile(MenuFileModel file) {
    HapticFeedback.lightImpact();
    bool isDeleting = false;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (dCtx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            'Delete menu file?',
            style: GoogleFonts.poppins(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.navy,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${file.title}"?',
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              color: AppColors.text,
            ),
          ),
          actions: [
            TextButton(
              onPressed: isDeleting ? null : () => Navigator.pop(dialogCtx),
              child: Text(
                'Cancel',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  color: AppColors.text,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: isDeleting
                  ? null
                  : () async {
                      setDialogState(() => isDeleting = true);
                      try {
                        final storage =
                            await TokenStorageService.getInstance();
                        final token = await storage.getAccessToken();

                        if (token != null && token.trim().isNotEmpty) {
                          final res = await _menuAssetRepository.deleteMenuAsset(
                            authToken: token,
                            assetId: file.id,
                          );
                          if (!mounted) return;
                          setState(() {
                            _menuFiles.removeWhere((f) => f.id == file.id);
                          });
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                          HapticFeedback.mediumImpact();
                          showTopSnackBar(
                            context,
                            message: res.message.isNotEmpty
                                ? res.message
                                : 'Menu asset deleted successfully',
                            isSuccess: true,
                          );
                        } else {
                          setState(() {
                            _menuFiles.removeWhere((f) => f.id == file.id);
                          });
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
                          HapticFeedback.mediumImpact();
                        }
                      } catch (e) {
                        if (dCtx.mounted) {
                          setDialogState(() => isDeleting = false);
                        }
                        if (mounted) {
                          showTopSnackBar(
                            context,
                            message: e.toString(),
                            isSuccess: false,
                          );
                        }
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: isDeleting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      'Delete',
                      style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _replaceFile(MenuFileModel file) async {
    if (_updatingAssetIds.contains(file.id)) return;
    HapticFeedback.selectionClick();

    final path = await _pickAssetPath();
    if (path == null || path.trim().isEmpty) return;

    final fileName = path.split(RegExp(r'[/\\]')).last;
    final ext = fileName.contains('.')
        ? fileName.split('.').last.toLowerCase()
        : 'jpg';
    final fallbackTitle = fileName.contains('.')
        ? fileName.substring(0, fileName.lastIndexOf('.'))
        : fileName;

    setState(() => _updatingAssetIds.add(file.id));

    try {
      final storage = await TokenStorageService.getInstance();
      final token = await storage.getAccessToken();

      if (token != null && token.trim().isNotEmpty) {
        final res = await _menuAssetRepository.updateMenuAsset(
          authToken: token,
          assetId: file.id,
          filePath: path,
        );
        if (!mounted) return;
        final asset = res.data;
        final isPdf = (asset?.isPdf ?? false) || ext == 'pdf';
        final typeLabel = isPdf ? 'PDF' : ext.toUpperCase();
        setState(() {
          final idx = _menuFiles.indexWhere((f) => f.id == file.id);
          if (idx != -1) {
            _menuFiles[idx] = MenuFileModel(
              id: (asset?.id.isNotEmpty ?? false) ? asset!.id : file.id,
              title: (asset?.title.isNotEmpty ?? false)
                  ? asset!.title
                  : fallbackTitle,
              subtitle: '$typeLabel · updated',
              isPdf: isPdf,
              filePath: path,
              fileUrl: asset?.fileUrl,
            );
          }
          _updatingAssetIds.remove(file.id);
        });
        HapticFeedback.mediumImpact();
        showTopSnackBar(
          context,
          message: res.message.isNotEmpty
              ? res.message
              : 'Menu asset updated successfully',
          isSuccess: true,
        );
      } else {
        final isPdf = ext == 'pdf';
        final typeLabel = isPdf ? 'PDF' : ext.toUpperCase();
        setState(() {
          final idx = _menuFiles.indexWhere((f) => f.id == file.id);
          if (idx != -1) {
            _menuFiles[idx] = MenuFileModel(
              id: file.id,
              title: fallbackTitle,
              subtitle: '$typeLabel · updated',
              isPdf: isPdf,
              filePath: path,
            );
          }
          _updatingAssetIds.remove(file.id);
        });
        HapticFeedback.mediumImpact();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _updatingAssetIds.remove(file.id));
      showTopSnackBar(
        context,
        message: e.toString(),
        isSuccess: false,
      );
    }
  }

  Widget _buildInputLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: AppColors.navy,
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint, {
    TextInputType keyboardType = TextInputType.text,
    int minLines = 1,
    int? maxLines = 1,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      minLines: minLines,
      maxLines: maxLines,
      textInputAction: (maxLines == null || maxLines > 1)
          ? TextInputAction.newline
          : null,
      onChanged: onChanged,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.navy,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.poppins(
          fontSize: 14,
          color: AppColors.text.withValues(alpha: 0.5),
        ),
        errorText: errorText,
        errorStyle: GoogleFonts.poppins(
          fontSize: 12,
          color: const Color(0xFFDC2626),
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.coral, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFDC2626)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        top: true,
        bottom: true,
        child: Column(
          children: [
            // Top Bar (.bar, style="padding-top: 4px")
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Back round button (.round)
                  GestureDetector(
                    onTap: () {
                      if (Navigator.canPop(context)) {
                        Navigator.pop(context);
                      }
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.line),
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 20,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                  ),

                  // Title (.bar__title)
                  Text(
                    'Menu',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),

                  // Add action round coral button (contextual to active tab)
                  GestureDetector(
                    onTap: () {
                      if (_selectedChipIndex == 0) {
                        _openAddCategorySheet();
                      } else if (_selectedChipIndex == 2) {
                        _uploadMenuAsset();
                      } else {
                        _openAddMenuItemSheet();
                      }
                    },
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.coral,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.coral),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.coral.withValues(alpha: 0.35),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Center(
                        child: Icon(
                          Icons.add_rounded,
                          size: 22,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Chips Bar (.chips, style="margin-top: 10px")
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: [
                  // Chip 1: Categories (selected by default)
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _onChipSelected(0),
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: _selectedChipIndex == 0
                              ? AppColors.navy
                              : Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _selectedChipIndex == 0
                                ? AppColors.navy
                                : AppColors.line,
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.category_outlined,
                                size: 15,
                                color: _selectedChipIndex == 0
                                    ? Colors.white
                                    : AppColors.navy,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Categories',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: _selectedChipIndex == 0
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: _selectedChipIndex == 0
                                      ? Colors.white
                                      : AppColors.navy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Chip 2: Menu items
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _onChipSelected(1),
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: _selectedChipIndex == 1
                              ? AppColors.navy
                              : Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _selectedChipIndex == 1
                                ? AppColors.navy
                                : AppColors.line,
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Center(
                            child: Text(
                              'Menu items',
                              style: GoogleFonts.poppins(
                                fontSize: 12.5,
                                fontWeight: _selectedChipIndex == 1
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: _selectedChipIndex == 1
                                    ? Colors.white
                                    : AppColors.navy,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),

                  // Chip 3: Photos & PDF
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _onChipSelected(2),
                      child: Container(
                        height: 36,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        decoration: BoxDecoration(
                          color: _selectedChipIndex == 2
                              ? AppColors.navy
                              : Colors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: _selectedChipIndex == 2
                                ? AppColors.navy
                                : AppColors.line,
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.description_outlined,
                                size: 15,
                                color: _selectedChipIndex == 2
                                    ? Colors.white
                                    : AppColors.navy,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'Photos & PDF',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.5,
                                  fontWeight: _selectedChipIndex == 2
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: _selectedChipIndex == 2
                                      ? Colors.white
                                      : AppColors.navy,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Separate Tab Views: 0 = Categories, 1 = Menu items, 2 = Photos & PDF
            Expanded(
              child: IndexedStack(
                index: _selectedChipIndex,
                children: [
                  // View 1: Categories Screen
                  MenuCategoriesBody(
                    categories: _categories,
                    itemCountsByCategoryId: _itemCountsByCategory(),
                    isLoading: _isLoadingCategories,
                    onAddCategory: _openAddCategorySheet,
                    onEditCategory: _openEditCategorySheet,
                    onDeleteCategory: _confirmDeleteCategory,
                  ),

                  // View 2: Menu Items Screen
                  _isLoadingMenuItems
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.coral,
                          ),
                        )
                      : _menuItems.isEmpty
                          ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: AppColors.line),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFFEF3EC),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Center(
                                      child: Icon(
                                        Icons.restaurant_menu_rounded,
                                        size: 26,
                                        color: AppColors.coral,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  Text(
                                    'No menu items yet',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.navy,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'Add dishes with prices and photos so guests can explore your menu.',
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      color: AppColors.text,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  SizedBox(
                                    width: double.infinity,
                                    height: 48,
                                    child: ElevatedButton.icon(
                                      onPressed: () => _openAddMenuItemSheet(),
                                      icon: const Icon(
                                        Icons.add_rounded,
                                        size: 18,
                                      ),
                                      label: Text(
                                        'Add item',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14.5,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.coral,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : SingleChildScrollView(
                          controller: _scrollController,
                          physics: const ClampingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              ..._categories.map((cat) {
                                final itemsInCat = _menuItems
                                    .where((it) => it.categoryId == cat.id)
                                    .toList();
                                return _buildCategorySection(cat, itemsInCat);
                              }),
                            ],
                          ),
                        ),

                  // View 3: Photos & PDF Screen
                  (_isLoadingAssets || (_isUploadingAsset && _menuFiles.isEmpty))
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.coral,
                          ),
                        )
                      : _menuFiles.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: AppColors.line),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 56,
                                        height: 56,
                                        decoration: const BoxDecoration(
                                          color: Color(0xFFFEF3EC),
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Center(
                                          child: Icon(
                                            Icons.file_upload_outlined,
                                            size: 26,
                                            color: AppColors.coral,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Text(
                                        'No menu photos or PDF yet',
                                        style: GoogleFonts.poppins(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.navy,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Upload photos or a PDF of your menu (JPG, PNG or PDF) so guests can view it.',
                                        textAlign: TextAlign.center,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          color: AppColors.text,
                                        ),
                                      ),
                                      const SizedBox(height: 18),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: ElevatedButton.icon(
                                          onPressed: _uploadMenuAsset,
                                          icon: const Icon(
                                            Icons.add_rounded,
                                            size: 18,
                                          ),
                                          label: Text(
                                            'Upload menu photos or PDF',
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: AppColors.coral,
                                            foregroundColor: Colors.white,
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            )
                          : SingleChildScrollView(
                              physics: const ClampingScrollPhysics(),
                              padding:
                                  const EdgeInsets.fromLTRB(20, 12, 20, 32),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Container(
                                    key: _photosSectionKey,
                                    padding:
                                        const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Menu photos & PDF',
                                          style: GoogleFonts.poppins(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                            color: AppColors.navy,
                                          ),
                                        ),
                                        Text(
                                          'Optional',
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: AppColors.text,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ..._menuFiles
                                      .map((file) => _buildFileCard(file)),
                                  const SizedBox(height: 6),
                                  _buildUploadButton(),
                                ],
                              ),
                            ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(
    MenuCategoryModel cat,
    List<MenuItemModel> items,
  ) {
    final countLabel =
        '${items.length} ${items.length == 1 ? 'item' : 'items'}';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header (.cat-head)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  cat.name,
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                Text(
                  countLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          // Card (.card-plain)
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.line),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: items.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text(
                        'No items in this category yet',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          color: AppColors.text.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                  )
                : Column(
                    children: List.generate(items.length, (index) {
                      final item = items[index];
                      final isLast = index == items.length - 1;
                      return Column(
                        children: [
                          _buildMenuItemRow(item),
                          if (!isLast)
                            const Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.line,
                            ),
                        ],
                      );
                    }),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItemRow(MenuItemModel item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Thumbnail (.mm-item__img)
          Opacity(
            opacity: item.isAvailable ? 1.0 : 0.45,
            child: ColorFiltered(
              colorFilter: item.isAvailable
                  ? const ColorFilter.mode(
                      Colors.transparent,
                      BlendMode.dst,
                    )
                  : const ColorFilter.matrix(<double>[
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0.2126, 0.7152, 0.0722, 0, 0,
                      0, 0, 0, 1, 0,
                    ]),
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.cream,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
              child: item.imagePath != null
                  ? Image.file(
                      File(item.imagePath!),
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 20,
                            color: Color(0xFFB5AD9F),
                          ),
                        );
                      },
                    )
                  : item.imageUrl != null && item.imageUrl!.trim().isNotEmpty
                      ? Image.network(
                          item.imageUrl!,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(
                                Icons.image_outlined,
                                size: 20,
                                color: Color(0xFFB5AD9F),
                              ),
                            );
                          },
                        )
                      : item.imageAsset != null
                          ? Image.asset(
                      item.imageAsset!,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 20,
                            color: Color(0xFFB5AD9F),
                          ),
                        );
                      },
                    )
                  : const Center(
                      child: Icon(
                        Icons.image_outlined,
                        size: 20,
                        color: Color(0xFFB5AD9F),
                      ),
                    ),
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Body (.mm-item__body)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  item.name,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    height: 19 / 14,
                    fontWeight: FontWeight.w600,
                    color: item.isAvailable ? AppColors.navy : AppColors.muted,
                    decoration: item.isAvailable
                        ? null
                        : TextDecoration.lineThrough,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 1),
                Text(
                  item.description,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    height: 17 / 12,
                    color: item.isAvailable ? AppColors.text : AppColors.muted,
                  ),
                ),
                const SizedBox(height: 2),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      item.price,
                      style: GoogleFonts.poppins(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: item.isAvailable
                            ? AppColors.navy
                            : AppColors.muted,
                      ),
                    ),
                    if (!item.isAvailable)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE5E7EB),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          'Not Available',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF4B5563),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Action 1: Edit button (.icon-btn)
          GestureDetector(
            onTap: () => _openAddMenuItemSheet(itemToEdit: item),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.line),
              ),
              child: const Center(
                child: Icon(
                  Icons.edit_outlined,
                  size: 16,
                  color: AppColors.navy,
                ),
              ),
            ),
          ),

          const SizedBox(width: 6),

          // Action 2: More button (.icon-btn)
          GestureDetector(
            onTap: () => _openItemMoreSheet(item, ),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.line),
              ),
              child: const Center(
                child: Icon(
                  Icons.more_horiz_rounded,
                  size: 18,
                  color: AppColors.navy,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileCard(MenuFileModel file) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            // Thumbnail (.file__thumb)
            Container(
              width: 52,
              height: 66,
              decoration: BoxDecoration(
                color: file.isPdf ? const Color(0xFFFFF0EC) : AppColors.cream,
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: file.isPdf
                    ? Center(
                        child: Text(
                          'PDF',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.coral,
                          ),
                        ),
                      )
                    : (file.filePath != null
                        ? Image.file(
                            File(file.filePath!),
                            width: 52,
                            height: 66,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return const Center(
                                child: Icon(
                                  Icons.image_outlined,
                                  size: 20,
                                  color: Color(0xFFB5AD9F),
                                ),
                              );
                            },
                          )
                        : file.fileUrl != null && file.fileUrl!.isNotEmpty
                            ? Image.network(
                                file.fileUrl!,
                                width: 52,
                                height: 66,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Icon(
                                      Icons.image_outlined,
                                      size: 20,
                                      color: Color(0xFFB5AD9F),
                                    ),
                                  );
                                },
                              )
                            : file.imageAsset != null
                                ? Image.asset(
                                    file.imageAsset!,
                                    width: 52,
                                    height: 66,
                                    fit: BoxFit.cover,
                                    errorBuilder:
                                        (context, error, stackTrace) {
                                      return const Center(
                                        child: Icon(
                                          Icons.image_outlined,
                                          size: 20,
                                          color: Color(0xFFB5AD9F),
                                        ),
                                      );
                                    },
                                  )
                                : const Center(
                                    child: Icon(
                                      Icons.image_outlined,
                                      size: 20,
                                      color: Color(0xFFB5AD9F),
                                    ),
                                  )),
              ),
            ),

            const SizedBox(width: 12),

            // Body (.file__body)
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    file.title,
                    style: GoogleFonts.poppins(
                      fontSize: 13.5,
                      height: 19 / 13.5,
                      fontWeight: FontWeight.w600,
                      color: AppColors.navy,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    file.subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11.5,
                      color: AppColors.text,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            const SizedBox(width: 10),

            // Acts (.file__acts)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Replace action (.icon-btn)
                GestureDetector(
                  onTap: _updatingAssetIds.contains(file.id)
                      ? null
                      : () => _replaceFile(file),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Center(
                      child: _updatingAssetIds.contains(file.id)
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.coral,
                              ),
                            )
                          : const Icon(
                              Icons.edit_outlined,
                              size: 16,
                              color: AppColors.navy,
                            ),
                    ),
                  ),
                ),

                const SizedBox(width: 6),

                // Delete action (.icon-btn)
                GestureDetector(
                  onTap: () => _deleteFile(file),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 16,
                        color: Color(0xFFFE552E),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadButton() {
    return GestureDetector(
      onTap: _isUploadingAsset ? null : _uploadMenuAsset,
      child: CustomPaint(
        painter: _DashedBorderPainter(
          color: const Color(0xFFD8D3CC),
          strokeWidth: 1.5,
          gap: 5.0,
          dash: 6.0,
          radius: 12.0,
        ),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: _isUploadingAsset
              ? const Center(
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: AppColors.coral,
                    ),
                  ),
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.file_upload_outlined,
                      size: 24,
                      color: AppColors.coral,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Upload menu photos or PDF',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'JPG, PNG or PDF',
                      style: GoogleFonts.poppins(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w400,
                        color: AppColors.text,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Custom painter to draw a dashed border matching [.upload { border: 1.5px dashed #d8d3cc; }]
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;
  final double radius;

  _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dash,
    required this.gap,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(radius),
    );

    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dash;
        final extract = metric.extractPath(
          distance,
          next > metric.length ? metric.length : next,
        );
        canvas.drawPath(extract, paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dash != dash ||
        oldDelegate.gap != gap ||
        oldDelegate.radius != radius;
  }
}


