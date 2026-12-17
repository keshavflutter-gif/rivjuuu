import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/extensions/localization_extension.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/storage/token_storage_service.dart';
import '../../../core/widgets/app_top_snack_bar.dart';
import '../../../core/widgets/restaurant_bottom_nav_bar.dart';
import '../../../data/models/restaurant/restaurant_coupon_api_model.dart';
import '../../../data/repositories/restaurant/restaurant_coupon_repository.dart';
import '../../restaurant_dashboard/view/restaurant_dashboard_page.dart';
import 'restaurant_coupon_detail_page.dart';

class RestaurantCouponsPage extends StatelessWidget {
  final int initialTab;

  const RestaurantCouponsPage({super.key, this.initialTab = 0});

  @override
  Widget build(BuildContext context) {
    return RestaurantDashboardPage(initialTab: 1);
  }
}

class RestaurantCouponsContentView extends StatefulWidget {
  final int initialTab;
  final RestaurantCouponRepository? couponRepository;
  final bool isActiveTab;

  const RestaurantCouponsContentView({
    super.key,
    this.initialTab = 0,
    this.couponRepository,
    this.isActiveTab = true,
  });

  @override
  State<RestaurantCouponsContentView> createState() =>
      _RestaurantCouponsContentViewState();
}

class _RestaurantCouponsContentViewState
    extends State<RestaurantCouponsContentView> {
  late int _selectedTab;
  late final ScrollController _scrollController;
  late final RestaurantCouponRepository _couponRepository;

  bool _isLoading = true;
  String? _errorMessage;
  final Set<String> _actionCouponIds = {};
  final Set<String> _deletingCouponIds = {};
  List<RestaurantCouponModel> _coupons = const [];
  CouponListCounts _counts = const CouponListCounts();
  CouponPlanSummary _planSummary = const CouponPlanSummary();

  static const List<String> _monthNames = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static const Map<String, String> _dayLabels = {
    'MON': 'Mon',
    'TUE': 'Tue',
    'WED': 'Wed',
    'THU': 'Thu',
    'FRI': 'Fri',
    'SAT': 'Sat',
    'SUN': 'Sun',
  };

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _scrollController = ScrollController();
    _couponRepository =
        widget.couponRepository ?? DefaultRestaurantCouponRepository();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.isActiveTab) {
        _fetchCoupons();
      }
    });
  }

  @override
  void didUpdateWidget(covariant RestaurantCouponsContentView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isActiveTab && widget.isActiveTab) {
      _fetchCoupons(showLoader: true);
    }
  }

  String _tabKey(int index) {
    switch (index) {
      case 1:
        return 'scheduled';
      case 2:
        return 'expired';
      default:
        return 'active';
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchCoupons({bool showLoader = true}) async {
    if (!mounted) return;
    final locale = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    setState(() {
      if (showLoader) {
        _isLoading = true;
      }
      _errorMessage = null;
    });

    try {
      final storage = await TokenStorageService.getInstance();
      final token = await storage.getAccessToken();
      if (token == null || token.trim().isEmpty) {
        if (!mounted) return;
        setState(() {
          _coupons = const [];
          _counts = const CouponListCounts();
          _planSummary = const CouponPlanSummary();
          _isLoading = false;
        });
        return;
      }

      final response = await _couponRepository.getCoupons(
        authToken: token,
        tab: _tabKey(_selectedTab),
        locale: locale,
      );
      if (!mounted) return;
      setState(() {
        _coupons = response.data.coupons;
        _counts = response.data.counts;
        _planSummary = response.data.planSummary;
        _isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.message;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Failed to load coupons: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _onActivateCoupon(RestaurantCouponModel coupon) async {
    if (coupon.id.isEmpty || _actionCouponIds.contains(coupon.id)) return;
    final storage = await TokenStorageService.getInstance();
    final token = await storage.getAccessToken();
    if (token == null || token.trim().isEmpty || !mounted) return;

    setState(() => _actionCouponIds.add(coupon.id));
    try {
      final response = await _couponRepository.toggleCouponStatus(
        authToken: token,
        couponId: coupon.id,
        isActive: true,
      );
      if (!mounted) return;
      showTopSnackBar(
        context,
        message: response.message.isNotEmpty
            ? response.message
            : 'Coupon activated successfully',
      );
      await _fetchCoupons(showLoader: false);
    } on ApiException catch (e) {
      if (mounted) {
        showTopSnackBar(context, message: e.message, isSuccess: false);
      }
    } catch (e) {
      if (mounted) {
        showTopSnackBar(
          context,
          message: 'Failed to activate coupon: $e',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _actionCouponIds.remove(coupon.id));
      }
    }
  }

  Future<void> _onReuseCoupon(RestaurantCouponModel coupon) async {
    if (coupon.id.isEmpty || _actionCouponIds.contains(coupon.id)) return;
    final storage = await TokenStorageService.getInstance();
    final token = await storage.getAccessToken();
    if (token == null || token.trim().isEmpty || !mounted) return;

    final now = DateTime.now();
    final validFrom = DateTime.utc(now.year, now.month, now.day);
    final endDay = validFrom.add(const Duration(days: 31));
    final validUntil = DateTime.utc(
      endDay.year,
      endDay.month,
      endDay.day,
      23,
      59,
      59,
    );

    setState(() => _actionCouponIds.add(coupon.id));
    try {
      final response = await _couponRepository.reuseCoupon(
        authToken: token,
        couponId: coupon.id,
        validFrom: validFrom.toIso8601String(),
        validUntil: validUntil.toIso8601String(),
        publishAsActive: true,
      );
      if (!mounted) return;
      showTopSnackBar(
        context,
        message: response.message.isNotEmpty
            ? response.message
            : 'Coupon reused and published successfully',
      );
      await _fetchCoupons(showLoader: false);
    } on ApiException catch (e) {
      if (mounted) {
        showTopSnackBar(context, message: e.message, isSuccess: false);
      }
    } catch (e) {
      if (mounted) {
        showTopSnackBar(
          context,
          message: 'Failed to reuse coupon: $e',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _actionCouponIds.remove(coupon.id));
      }
    }
  }

  Future<void> _onDeleteCoupon(RestaurantCouponModel coupon) async {
    if (coupon.id.isEmpty || _deletingCouponIds.contains(coupon.id)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Delete coupon',
          style: GoogleFonts.poppins(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColors.navy,
          ),
        ),
        content: Text(
          'Are you sure you want to delete "${coupon.title}"?',
          style: GoogleFonts.poppins(
            fontSize: 13.5,
            color: AppColors.text,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w500,
                color: AppColors.text,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE03131),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(
              'Delete',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final storage = await TokenStorageService.getInstance();
    final token = await storage.getAccessToken();
    if (token == null || token.trim().isEmpty || !mounted) return;

    setState(() => _deletingCouponIds.add(coupon.id));
    try {
      final response = await _couponRepository.deleteCoupon(
        authToken: token,
        couponId: coupon.id,
      );
      if (!mounted) return;
      showTopSnackBar(
        context,
        message: response.message.isNotEmpty
            ? response.message
            : 'Coupon deleted successfully',
      );
      await _fetchCoupons(showLoader: false);
    } on ApiException catch (e) {
      if (mounted) {
        showTopSnackBar(context, message: e.message, isSuccess: false);
      }
    } catch (e) {
      if (mounted) {
        showTopSnackBar(
          context,
          message: 'Failed to delete coupon: $e',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _deletingCouponIds.remove(coupon.id));
      }
    }
  }

  List<RestaurantCouponModel> _couponsForTab(int tabIndex) {
    return _coupons.where((c) {
      final normalizedTab = c.tab.trim().toLowerCase();
      final normalizedStatus = c.status.trim().toUpperCase();
      if (tabIndex == 0) {
        if (normalizedTab.isNotEmpty) return normalizedTab == 'active';
        return normalizedStatus == 'ACTIVE';
      }
      if (tabIndex == 1) {
        if (normalizedTab.isNotEmpty) return normalizedTab == 'scheduled';
        return normalizedStatus == 'SCHEDULED';
      }
      if (normalizedTab.isNotEmpty) {
        return normalizedTab != 'active' && normalizedTab != 'scheduled';
      }
      return normalizedStatus != 'ACTIVE' && normalizedStatus != 'SCHEDULED';
    }).toList();
  }

  String _formatShortDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return '';
    return '${dt.day} ${_monthNames[dt.month - 1]}';
  }

  String _formatFullDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final dt = DateTime.tryParse(raw.trim());
    if (dt == null) return '';
    return '${dt.day} ${_monthNames[dt.month - 1]} ${dt.year}';
  }

  String _formatDays(List<String> days) {
    if (days.isEmpty) return '';
    if (days.length == 7) return 'Mon–Sun';
    return days.map((d) => _dayLabels[d.toUpperCase()] ?? d).join(', ');
  }

  String _formatHours(RestaurantCouponModel c) {
    final daysStr = _formatDays(c.availableDays);
    final hasStart = c.startTime != null && c.startTime!.trim().isNotEmpty;
    final hasEnd = c.endTime != null && c.endTime!.trim().isNotEmpty;
    final timeStr = (hasStart && hasEnd) ? '${c.startTime}–${c.endTime}' : '';
    if (daysStr.isNotEmpty && timeStr.isNotEmpty) return '$daysStr, $timeStr';
    if (daysStr.isNotEmpty) return daysStr;
    return timeStr;
  }

  String _formatCouponDesc(RestaurantCouponModel c) {
    final parts = <String>[];
    final from = _formatShortDate(c.validFrom);
    final until = _formatShortDate(c.validUntil);
    if (from.isNotEmpty && until.isNotEmpty) {
      parts.add('$from – $until');
    } else if (until.isNotEmpty) {
      parts.add('Until $until');
    }
    if (c.minimumPurchaseHuf != null && c.minimumPurchaseHuf! > 0) {
      parts.add('Min. ${c.minimumPurchaseHuf} HUF');
    } else if (c.availableDays.isNotEmpty && c.availableDays.length < 7) {
      parts.add(_formatDays(c.availableDays));
    }
    if (parts.isNotEmpty) return parts.join(' · ');
    return c.description;
  }

  String _formatStatusLabel(RestaurantCouponModel c, _CouponStatusType type) {
    final raw = c.displayStatus.trim().isNotEmpty
        ? c.displayStatus.trim()
        : c.status.trim();
    if (raw.isNotEmpty) {
      return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
    }
    switch (type) {
      case _CouponStatusType.active:
        return 'Active';
      case _CouponStatusType.scheduled:
        return 'Scheduled';
      case _CouponStatusType.expired:
        return 'Expired';
      case _CouponStatusType.inactive:
        return 'Inactive';
    }
  }

  _CouponStatusType _resolveStatusType(RestaurantCouponModel c) {
    final normalizedTab = c.tab.trim().toLowerCase();
    final normalizedStatus = c.status.trim().toUpperCase();
    final normalizedDisplay = c.displayStatus.trim().toUpperCase();

    if (normalizedStatus == 'EXPIRED' || normalizedDisplay == 'EXPIRED') {
      return _CouponStatusType.expired;
    }
    if (normalizedStatus == 'DEACTIVATED' ||
        normalizedStatus == 'INACTIVE' ||
        normalizedDisplay == 'INACTIVE') {
      return _CouponStatusType.inactive;
    }
    if (normalizedTab == 'expired' || normalizedTab == 'inactive') {
      return normalizedTab == 'inactive'
          ? _CouponStatusType.inactive
          : _CouponStatusType.expired;
    }
    if (normalizedTab == 'scheduled' || normalizedStatus == 'SCHEDULED') {
      return _CouponStatusType.scheduled;
    }
    if (normalizedTab == 'active' || normalizedStatus == 'ACTIVE') {
      return _CouponStatusType.active;
    }
    return _selectedTab == 2
        ? _CouponStatusType.expired
        : (_selectedTab == 1
            ? _CouponStatusType.scheduled
            : _CouponStatusType.active);
  }

  @override
  Widget build(BuildContext context) {
    final activeCount =
        _counts.active > 0 ? _counts.active : _couponsForTab(0).length;
    final scheduledCount =
        _counts.scheduled > 0 ? _counts.scheduled : _couponsForTab(1).length;
    final expiredCount = _counts.expiredInactive > 0
        ? _counts.expiredInactive
        : _couponsForTab(2).length;

    return Column(
      children: [
        // Top Bar (.bar)
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                context.l10n.navCoupons,
                style: GoogleFonts.poppins(
                  fontSize: 22,
                  height: 1.36,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              SizedBox(
                height: 36,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await Navigator.pushNamed(
                      context,
                      AppRoutes.restaurantCouponForm,
                    );
                    if (mounted) {
                      _fetchCoupons();
                    }
                  },
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: Text(
                    context.l10n.createCoupon,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.coral,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Tabs (.tabs)
        Container(
          decoration: const BoxDecoration(
            color: AppColors.cream,
            border: Border(bottom: BorderSide(color: AppColors.line)),
          ),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                _buildTab(0, 'Active · $activeCount'),
                const SizedBox(width: 22),
                _buildTab(1, 'Scheduled · $scheduledCount'),
                const SizedBox(width: 22),
                _buildTab(
                  2,
                  expiredCount > 0
                      ? 'Expired / inactive · $expiredCount'
                      : 'Expired / inactive',
                ),
              ],
            ),
          ),
        ),

        // Scrollable Content (.scroll)
        Expanded(
          child: RefreshIndicator(
            color: AppColors.coral,
            onRefresh: () => _fetchCoupons(showLoader: false),
            child: SingleChildScrollView(
              controller: _scrollController,
              physics: const AlwaysScrollableScrollPhysics(
                parent: ClampingScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 100),
              child: _buildTabContent(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTab(int index, String title) {
    final isSelected = _selectedTab == index;
    return GestureDetector(
      onTap: () {
        if (_selectedTab == index) return;
        setState(() => _selectedTab = index);
        _fetchCoupons();
      },
      child: Container(
        height: 46,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: isSelected
              ? const Border(
                  bottom: BorderSide(
                    color: AppColors.coral,
                    width: 3,
                  ),
                )
              : null,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColors.navy : const Color(0xFF71717A),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 80),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.coral),
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: Color(0xFFE03131),
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton(
              onPressed: _fetchCoupons,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.coral,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Retry',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      );
    }

    final list = _couponsForTab(_selectedTab);

    if (list.isEmpty) {
      final emptyTitle = _selectedTab == 0
          ? 'No active coupons yet'
          : (_selectedTab == 1
              ? 'No scheduled coupons'
              : 'No expired or inactive coupons');
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 64),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.confirmation_number_outlined,
                size: 42,
                color: Color(0xFF9CA3AF),
              ),
              const SizedBox(height: 12),
              Text(
                emptyTitle,
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
              if (_selectedTab == 0) ...[
                const SizedBox(height: 6),
                Text(
                  'Tap "Create coupon" to add your first offer.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: AppColors.text,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        for (int i = 0; i < list.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _buildCouponCard(list[i]),
        ],
        const SizedBox(height: 12),
        if (_selectedTab == 0 && _planSummary.planName.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 20),
            child: Text(
              _planSummary.couponLimit != null
                  ? '${_planSummary.activeCount} of ${_planSummary.couponLimit} active coupons on your ${_planSummary.planName} plan'
                  : '${_planSummary.activeCount} active coupons on your ${_planSummary.planName} plan',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.text,
              ),
            ),
          )
        else if (_selectedTab == 1)
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 20),
            child: Text(
              'Scheduled coupons will automatically activate on their start date.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.text,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBadgeIcon(
    RestaurantCouponModel coupon,
    bool isMuted,
  ) {
    final fg = isMuted ? const Color(0xFF71717A) : Colors.white;
    final type = coupon.type.trim().toUpperCase();

    if (coupon.discountPercent != null && coupon.discountPercent! > 0) {
      return Text(
        '${coupon.discountPercent}%',
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      );
    }
    if (type == 'BUY_ONE_GET_ONE') {
      return Text(
        '1+1',
        style: GoogleFonts.poppins(
          fontSize: 15,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      );
    }
    if (type == 'GIFT_ITEM') {
      return RestaurantGiftIcon(size: 24, color: fg);
    }
    if (type == 'HAPPY_HOUR') {
      return Icon(Icons.access_time_rounded, size: 24, color: fg);
    }
    if (type == 'SECRET_MENU') {
      return Icon(Icons.lock_outline_rounded, size: 22, color: fg);
    }
    if (type == 'MENU_DEAL' || type == 'MENU_COMBO') {
      return Icon(Icons.restaurant_rounded, size: 22, color: fg);
    }
    if (type == 'FLASH_SALE') {
      return Icon(Icons.bolt_rounded, size: 24, color: fg);
    }
    if (type == 'FIXED_VALUE' && coupon.fixedDiscountHuf != null) {
      return Text(
        '${coupon.fixedDiscountHuf}',
        style: GoogleFonts.poppins(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }
    return Icon(Icons.confirmation_number_outlined, size: 22, color: fg);
  }

  Widget _buildCouponCard(RestaurantCouponModel coupon) {
    final statusType = _resolveStatusType(coupon);
    final isMuted = statusType == _CouponStatusType.expired ||
        statusType == _CouponStatusType.inactive;
    final typeUpper = coupon.type.trim().toUpperCase();
    final valBg = isMuted
        ? const Color(0xFFE9E3D8)
        : (typeUpper == 'HAPPY_HOUR' ? AppColors.navy : AppColors.coral);

    final category = coupon.typeLabel.trim().isNotEmpty
        ? coupon.typeLabel.trim()
        : coupon.type.replaceAll('_', ' ');
    final title = coupon.title.trim();
    final desc = _formatCouponDesc(coupon);
    final statusLabel = _formatStatusLabel(coupon, statusType);
    final redeemedCount = '${coupon.redeemedCount}';
    final ptsText =
        coupon.pointsAwarded > 0 ? '+${coupon.pointsAwarded} pts each' : null;

    final validFromFull = _formatFullDate(coupon.validFrom);
    final validUntilFull = _formatFullDate(coupon.validUntil);
    final validityText = (validFromFull.isNotEmpty && validUntilFull.isNotEmpty)
        ? '$statusLabel · $validFromFull – $validUntilFull'
        : '$statusLabel · $desc';

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.restaurantCouponDetail,
          arguments: RestaurantCouponDetailArgs(
            coupon: coupon,
            title: title,
            shortTitle:
                title.length > 25 ? '${title.substring(0, 24)}...' : title,
            typeTag: category,
            discountVal: coupon.benefitLabel.trim().isNotEmpty
                ? coupon.benefitLabel.trim()
                : (coupon.discountPercent != null
                    ? '${coupon.discountPercent}% OFF'
                    : category),
            validity: validityText,
            minSpend: (coupon.minimumPurchaseHuf != null &&
                    coupon.minimumPurchaseHuf! > 0)
                ? 'Minimum spend ${coupon.minimumPurchaseHuf} HUF'
                : 'No minimum spend',
            hours: _formatHours(coupon),
            frequency: coupon.maxUsesPerCustomer == 1
                ? 'Once per customer'
                : '${coupon.maxUsesPerCustomer} times per customer',
            points: '+${coupon.pointsAwarded} loyalty points',
            viewsCount: '${coupon.viewsCount}',
            viewsDelta: '+0%',
            redemptionsCount: '${coupon.redeemedCount}',
            redemptionsDelta: '+0%',
            redemptionRate: coupon.viewsCount > 0
                ? '${((coupon.redeemedCount / coupon.viewsCount) * 100).toStringAsFixed(1)}%'
                : '0%',
            repeatGuests: '0',
            initialActive: statusType == _CouponStatusType.active,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row (.mc__top)
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: valBg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(child: _buildBadgeIcon(coupon, isMuted)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        category.toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          height: 1.36,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.55,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        title,
                        style: GoogleFonts.poppins(
                          fontSize: 14.5,
                          height: 1.38,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                      if (desc.isNotEmpty) ...[
                        const SizedBox(height: 1),
                        Text(
                          desc,
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            height: 1.42,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _buildStatusPill(statusLabel, statusType),
              ],
            ),

            const SizedBox(height: 10),

            // Bottom stats row (.mc__stats)
            Container(
              padding: const EdgeInsets.only(top: 10),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.line)),
              ),
              child: Row(
                children: [
                  RichText(
                    text: TextSpan(
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.text,
                      ),
                      children: [
                        TextSpan(
                          text: redeemedCount,
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                            fontSize: 13,
                          ),
                        ),
                        const TextSpan(text: ' redeemed'),
                      ],
                    ),
                  ),
                  if (!isMuted && ptsText != null) ...[
                    const SizedBox(width: 16),
                    RichText(
                      text: TextSpan(
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: AppColors.text,
                        ),
                        children: [
                          TextSpan(
                            text: ptsText.split(' ').first,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                              fontSize: 13,
                            ),
                          ),
                          TextSpan(
                            text: ' ${ptsText.split(' ').skip(1).join(' ')}',
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Spacer(),
                  if (_deletingCouponIds.contains(coupon.id))
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFE03131),
                        ),
                      ),
                    )
                  else
                    GestureDetector(
                      onTap: () => _onDeleteCoupon(coupon),
                      behavior: HitTestBehavior.opaque,
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                          color: Color(0xFFE03131),
                        ),
                      ),
                    ),
                  const SizedBox(width: 6),
                  if (_actionCouponIds.contains(coupon.id))
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.coral,
                      ),
                    )
                  else if (statusType == _CouponStatusType.expired)
                    GestureDetector(
                      onTap: () => _onReuseCoupon(coupon),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: Text(
                          'Reuse',
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.coral,
                          ),
                        ),
                      ),
                    )
                  else if (statusType == _CouponStatusType.inactive)
                    GestureDetector(
                      onTap: () => _onActivateCoupon(coupon),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 2,
                        ),
                        child: Text(
                          'Activate',
                          style: GoogleFonts.poppins(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.coral,
                          ),
                        ),
                      ),
                    )
                  else
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.navy,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusPill(String status, _CouponStatusType type) {
    Color bg;
    Color fg;

    switch (type) {
      case _CouponStatusType.active:
        bg = const Color(0xFFE6F4EA);
        fg = const Color(0xFF1F7A45);
        break;
      case _CouponStatusType.scheduled:
        bg = const Color(0xFFFDF0D9);
        fg = const Color(0xFF8A5300);
        break;
      case _CouponStatusType.expired:
      case _CouponStatusType.inactive:
        bg = const Color(0xFFF1ECE2);
        fg = const Color(0xFF52525B);
        break;
    }

    return Container(
      height: 22,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: fg,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 4),
          Text(
            status,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

enum _CouponStatusType {
  active,
  scheduled,
  expired,
  inactive,
}
