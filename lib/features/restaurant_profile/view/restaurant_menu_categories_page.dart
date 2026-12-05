import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/storage/token_storage_service.dart';
import '../../../core/widgets/app_top_snack_bar.dart';
import '../../../data/models/restaurant/menu_category_api_model.dart';
import '../../../data/repositories/restaurant/menu_category_repository.dart';
import 'restaurant_menu_manage_page.dart';

/// Arguments passed to [RestaurantMenuCategoriesPage]
class RestaurantMenuCategoriesArgs {
  final List<MenuCategoryModel> categories;
  final Map<String, int> itemCountsByCategoryId;

  const RestaurantMenuCategoriesArgs({
    required this.categories,
    this.itemCountsByCategoryId = const {},
  });
}

/// Reusable Menu Categories body (used both in [RestaurantMenuCategoriesPage]
/// and as Tab 0 inside [RestaurantMenuManagePage]).
class MenuCategoriesBody extends StatelessWidget {
  final List<MenuCategoryModel> categories;
  final Map<String, int> itemCountsByCategoryId;
  final bool isLoading;
  final VoidCallback onAddCategory;
  final ValueChanged<MenuCategoryModel> onEditCategory;
  final ValueChanged<MenuCategoryModel> onDeleteCategory;

  const MenuCategoriesBody({
    super.key,
    required this.categories,
    this.itemCountsByCategoryId = const {},
    this.isLoading = false,
    required this.onAddCategory,
    required this.onEditCategory,
    required this.onDeleteCategory,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: AppColors.coral,
        ),
      );
    }

    if (categories.isEmpty) {
      return Center(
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
                  'No menu categories yet',
                  style: GoogleFonts.poppins(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Create categories like Starters, Main dishes, or Desserts to organize your menu.',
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
                    onPressed: onAddCategory,
                    icon: const Icon(LucideIcons.plus, size: 18),
                    label: Text(
                      'Add category',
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
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      physics: const ClampingScrollPhysics(),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'ALL CATEGORIES',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.6,
                  color: AppColors.muted,
                ),
              ),
              Text(
                '${categories.length} ${categories.length == 1 ? 'category' : 'categories'}',
                style: GoogleFonts.poppins(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (int i = 0; i < categories.length; i++) ...[
                _buildCategoryRow(categories[i]),
                if (i < categories.length - 1)
                  const Divider(
                    height: 1,
                    thickness: 1,
                    color: AppColors.line,
                  ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        GestureDetector(
          onTap: onAddCategory,
          child: Container(
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.line),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  LucideIcons.plus,
                  size: 18,
                  color: AppColors.navy,
                ),
                const SizedBox(width: 6),
                Text(
                  'Add category',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryRow(MenuCategoryModel cat) {
    final count = itemCountsByCategoryId[cat.id] ?? 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFFEF3EC),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(
                Icons.restaurant_menu_rounded,
                size: 20,
                color: AppColors.coral,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cat.name,
                  style: GoogleFonts.poppins(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.navy,
                  ),
                ),
                Text(
                  '$count ${count == 1 ? 'item' : 'items'}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => onEditCategory(cat),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.cream,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Icon(
                  LucideIcons.pencil,
                  size: 16,
                  color: AppColors.navy,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => onDeleteCategory(cat),
            child: Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Center(
                child: Icon(
                  LucideIcons.trash2,
                  size: 16,
                  color: Color(0xFFDC2626),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Dedicated Menu Categories management screen (List, Create, Edit, Delete)
/// matching the Rivjuuu restaurant design system.
class RestaurantMenuCategoriesPage extends StatefulWidget {
  final List<MenuCategoryModel> initialCategories;
  final Map<String, int> itemCountsByCategoryId;
  final MenuCategoryRepository? menuCategoryRepository;

  const RestaurantMenuCategoriesPage({
    super.key,
    this.initialCategories = const [],
    this.itemCountsByCategoryId = const {},
    this.menuCategoryRepository,
  });

  @override
  State<RestaurantMenuCategoriesPage> createState() =>
      _RestaurantMenuCategoriesPageState();
}

class _RestaurantMenuCategoriesPageState
    extends State<RestaurantMenuCategoriesPage> {
  late List<MenuCategoryModel> _categories;
  late final MenuCategoryRepository _repository;

  @override
  void initState() {
    super.initState();
    _repository =
        widget.menuCategoryRepository ?? DefaultMenuCategoryRepository();
    _categories = List<MenuCategoryModel>.from(widget.initialCategories);
  }

  void _popWithResult() {
    Navigator.of(context).pop(List<MenuCategoryModel>.from(_categories));
  }

  void _openCategoryFormSheet({MenuCategoryModel? existing}) {
    HapticFeedback.lightImpact();
    final isEdit = existing != null;
    final nameController = TextEditingController(text: existing?.name ?? '');
    final descController = TextEditingController(text: existing?.name ?? '');
    String? errorText;
    bool isSaving = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return Container(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetCtx).viewInsets.bottom,
              ),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Center(
                        child: Container(
                          width: 38,
                          height: 4,
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: AppColors.line,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isEdit ? 'Edit category' : 'Add category',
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
                              child: const Center(
                                child: Icon(
                                  LucideIcons.x,
                                  size: 18,
                                  color: AppColors.navy,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Category name',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: nameController,
                        autofocus: true,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.navy,
                        ),
                        decoration: InputDecoration(
                          hintText: 'e.g. Appetizers, Starters, Wines',
                          errorText: errorText,
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 13.5,
                            color: AppColors.muted,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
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
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Description',
                        style: GoogleFonts.poppins(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextField(
                        controller: descController,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: AppColors.navy,
                        ),
                        decoration: InputDecoration(
                          hintText: 'e.g. Desserts, Sweet treats',
                          hintStyle: GoogleFonts.poppins(
                            fontSize: 13.5,
                            color: AppColors.muted,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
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
                        ),
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 50,
                        child: ElevatedButton(
                          onPressed: isSaving
                              ? null
                              : () async {
                                  final name = nameController.text.trim();
                                  if (name.isEmpty) {
                                    setSheetState(() {
                                      errorText =
                                          'Please enter a category name';
                                    });
                                    return;
                                  }

                                  final desc = descController.text.trim();
                                  final effectiveDesc =
                                      desc.isNotEmpty ? desc : name;

                                  setSheetState(() => isSaving = true);
                                  try {
                                    final storage =
                                        await TokenStorageService.getInstance();
                                    final token =
                                        await storage.getAccessToken();

                                    if (isEdit) {
                                      if (token != null &&
                                          token.trim().isNotEmpty) {
                                        final res = await _repository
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
                                            _categories[idx] =
                                                MenuCategoryModel(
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
                                            _categories[idx] =
                                                MenuCategoryModel(
                                              id: existing.id,
                                              name: name,
                                              description: effectiveDesc,
                                            );
                                          }
                                        });
                                        if (ctx.mounted) Navigator.pop(ctx);
                                      }
                                      return;
                                    }

                                    if (token != null &&
                                        token.trim().isNotEmpty) {
                                      final res =
                                          await _repository.createMenuSection(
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
                                      setState(() {
                                        _categories.add(
                                          MenuCategoryModel(
                                            id: 'cat_${DateTime.now().millisecondsSinceEpoch}',
                                            name: name,
                                          ),
                                        );
                                      });
                                      if (ctx.mounted) Navigator.pop(ctx);
                                    }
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
                                  isEdit ? 'Save changes' : 'Create category',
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
    final itemCount = widget.itemCountsByCategoryId[category.id] ?? 0;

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
                          final res = await _repository.deleteMenuSection(
                            authToken: token,
                            sectionId: category.id,
                          );
                          if (!mounted) return;
                          setState(() {
                            _categories.removeWhere((c) => c.id == category.id);
                          });
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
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
                          });
                          if (dialogCtx.mounted) Navigator.pop(dialogCtx);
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

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _popWithResult();
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: SafeArea(
          child: Column(
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        _popWithResult();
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
                            LucideIcons.arrowLeft,
                            size: 20,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        'Menu categories',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => _openCategoryFormSheet(),
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.coral,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.coral.withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            LucideIcons.plus,
                            size: 20,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Body
              Expanded(
                child: MenuCategoriesBody(
                  categories: _categories,
                  itemCountsByCategoryId: widget.itemCountsByCategoryId,
                  onAddCategory: () => _openCategoryFormSheet(),
                  onEditCategory: (cat) => _openCategoryFormSheet(existing: cat),
                  onDeleteCategory: _confirmDeleteCategory,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
