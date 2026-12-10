import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:rivjuuu/core/constants/app_colors.dart';
import 'package:rivjuuu/core/extensions/localization_extension.dart';
import 'package:rivjuuu/core/routes/app_router.dart';
import 'package:rivjuuu/core/storage/token_storage_service.dart';
import 'package:rivjuuu/core/utils/localized_messages.dart';
import 'package:rivjuuu/core/widgets/app_top_snack_bar.dart';
import 'package:rivjuuu/data/models/customer/customer_settings_model.dart';
import 'package:rivjuuu/data/repositories/common/static_page_repository.dart';
import 'package:rivjuuu/data/repositories/customer/customer_settings_repository.dart';
import 'package:rivjuuu/features/auth/logout/bloc/logout_bloc.dart';
import 'package:rivjuuu/features/auth/logout/bloc/logout_event.dart';
import 'package:rivjuuu/features/auth/logout/bloc/logout_state.dart';
import 'package:rivjuuu/features/language/bloc/language_bloc.dart';
import 'package:rivjuuu/features/language/bloc/language_event.dart';
import 'package:rivjuuu/features/profile/view/static_page_view.dart';

class SettingsView extends StatefulWidget {
  final CustomerSettingsRepository? customerSettingsRepository;
  final StaticPageRepository? staticPageRepository;

  const SettingsView({
    super.key,
    this.customerSettingsRepository,
    this.staticPageRepository,
  });

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  late final ScrollController _scrollController;
  late final CustomerSettingsRepository _settingsRepository;

  bool _isLoading = true;
  String? _updatingSwitchKey;

  // Privacy settings (API codes: PRIVATE, FRIENDS_ONLY, PUBLIC)
  String _profileVisibilityCode = 'FRIENDS_ONLY';
  String _visitVisibilityCode = 'FRIENDS_ONLY';
  String _reviewsVisibilityCode = 'PUBLIC';

  // Notification switches
  bool _couponNotifications = true;
  bool _rewardNotifications = true;
  bool _socialNotifications = false;

  String _languageCode = 'en';

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _settingsRepository =
        widget.customerSettingsRepository ?? DefaultCustomerSettingsRepository();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    try {
      final storage = await TokenStorageService.getInstance();
      final token = await storage.getAccessToken();
      if (token == null || token.trim().isEmpty) {
        if (mounted) {
          setState(() => _isLoading = false);
        }
        return;
      }

      final data = await _settingsRepository.getSettings(authToken: token);
      if (!mounted) return;

      _applySettingsData(data);
      setState(() => _isLoading = false);
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        showTopSnackBar(
          context,
          message: e.toString(),
          isSuccess: false,
        );
      }
    }
  }

  void _applySettingsData(CustomerSettingsData data) {
    _profileVisibilityCode = _normalizeVisibilityCode(
      data.privacy.profileVisibility,
    );
    _visitVisibilityCode = _normalizeVisibilityCode(
      data.privacy.visitVisibility,
    );
    _reviewsVisibilityCode = _normalizeVisibilityCode(
      data.privacy.reviewVisibility,
    );
    _couponNotifications = data.notifications.couponsAndOffers;
    _rewardNotifications = data.notifications.rewardsAndGiveaways;
    _socialNotifications = data.notifications.friendsAndReviews;
    if (data.account.language.isNotEmpty) {
      _languageCode = data.account.language;
    }
  }

  String _normalizeVisibilityCode(String raw) {
    switch (raw.trim().toUpperCase()) {
      case 'PRIVATE':
        return 'PRIVATE';
      case 'PUBLIC':
        return 'PUBLIC';
      case 'FRIENDS_ONLY':
      default:
        return 'FRIENDS_ONLY';
    }
  }

  String _visibilityLabel(BuildContext context, String code) {
    final l10n = context.l10n;
    switch (code) {
      case 'PRIVATE':
        return l10n.visibilityPrivate;
      case 'PUBLIC':
        return l10n.visibilityPublic;
      case 'FRIENDS_ONLY':
      default:
        return l10n.visibilityFriends;
    }
  }

  Future<bool> _saveSettingsToApi({
    String? profileAndActivity,
    String? latestVisit,
    String? reviews,
    bool? couponsAndOffers,
    bool? rewardsAndGiveaways,
    bool? friendsAndReviews,
    String? language,
    bool showSuccessSnackBar = true,
  }) async {
    String currentLang = _languageCode;
    try {
      currentLang = context.read<LanguageBloc>().state.selectedLanguage;
    } catch (_) {}

    final request = UpdateCustomerSettingsRequest(
      profileAndActivity: profileAndActivity ?? _profileVisibilityCode,
      latestVisit: latestVisit ?? _visitVisibilityCode,
      reviews: reviews ?? _reviewsVisibilityCode,
      couponsAndOffers: couponsAndOffers ?? _couponNotifications,
      rewardsAndGiveaways: rewardsAndGiveaways ?? _rewardNotifications,
      friendsAndReviews: friendsAndReviews ?? _socialNotifications,
      language: language ?? currentLang,
    );

    try {
      final storage = await TokenStorageService.getInstance();
      final token = await storage.getAccessToken();

      if (token == null || token.trim().isEmpty) {
        if (mounted) {
          setState(() {
            _profileVisibilityCode = request.profileAndActivity;
            _visitVisibilityCode = request.latestVisit;
            _reviewsVisibilityCode = request.reviews;
            _couponNotifications = request.couponsAndOffers;
            _rewardNotifications = request.rewardsAndGiveaways;
            _socialNotifications = request.friendsAndReviews;
            _languageCode = request.language;
          });
        }
        return true;
      }

      final response = await _settingsRepository.updateSettings(
        authToken: token,
        request: request,
      );

      if (!mounted) return false;

      if (response.data != null) {
        setState(() => _applySettingsData(response.data!));
      } else {
        setState(() {
          _profileVisibilityCode = request.profileAndActivity;
          _visitVisibilityCode = request.latestVisit;
          _reviewsVisibilityCode = request.reviews;
          _couponNotifications = request.couponsAndOffers;
          _rewardNotifications = request.rewardsAndGiveaways;
          _socialNotifications = request.friendsAndReviews;
          _languageCode = request.language;
        });
      }

      if (showSuccessSnackBar) {
        showTopSnackBar(
          context,
          message: response.message.isNotEmpty
              ? response.message
              : 'Settings updated successfully',
          isSuccess: true,
        );
      }
      return true;
    } catch (e) {
      if (mounted) {
        showTopSnackBar(
          context,
          message: e.toString(),
          isSuccess: false,
        );
      }
      return false;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    String currentLangCode = 'en';
    try {
      currentLangCode = context.watch<LanguageBloc>().state.selectedLanguage;
    } catch (_) {}
    final currentLangDisplay =
        currentLangCode == 'hu' ? l10n.languageHungarian : l10n.languageEnglish;

    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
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
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      l10n.settingsItem,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                        letterSpacing: -0.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Content Groups
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.coral,
                      ),
                    )
                  : SingleChildScrollView(
                controller: _scrollController,
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Group 1: Account
                    _buildSectionHeader(l10n.accountSection),
                    _buildCardGroup([
                      _buildRow(
                        icon: Icons.lock_outline_rounded,
                        label: l10n.changePassword,
                        onTap: () {
                          Navigator.of(context).pushNamed(AppRoutes.newPassword);
                        },
                      ),
                      _buildDivider(),
                      _buildRow(
                        icon: Icons.language_rounded,
                        label: l10n.language,
                        value: currentLangDisplay,
                        onTap: _showLanguageSelector,
                      ),
                    ]),
                    const SizedBox(height: 20),

                    // Group 2: Privacy
                    _buildSectionHeader(l10n.privacySection),
                    _buildCardGroup([
                      _buildRow(
                        icon: Icons.person_outline_rounded,
                        label: l10n.profileAndActivity,
                        value: _visibilityLabel(context, _profileVisibilityCode),
                        onTap: () => _showVisibilitySheet(
                          title: l10n.profileAndActivity,
                          description: l10n.profileAndActivityDesc,
                          currentCode: _profileVisibilityCode,
                          onSave: (code) => _saveSettingsToApi(
                            profileAndActivity: code,
                          ),
                        ),
                      ),
                      _buildDivider(),
                      _buildRow(
                        icon: Icons.location_on_outlined,
                        label: l10n.latestVisit,
                        value: _visibilityLabel(context, _visitVisibilityCode),
                        onTap: () => _showVisibilitySheet(
                          title: l10n.latestVisit,
                          description: l10n.latestVisitDesc,
                          currentCode: _visitVisibilityCode,
                          onSave: (code) => _saveSettingsToApi(
                            latestVisit: code,
                          ),
                        ),
                      ),
                      _buildDivider(),
                      _buildRow(
                        icon: Icons.edit_outlined,
                        label: l10n.reviews,
                        value: _visibilityLabel(context, _reviewsVisibilityCode),
                        onTap: () => _showVisibilitySheet(
                          title: l10n.reviews,
                          description: l10n.reviewsDesc,
                          currentCode: _reviewsVisibilityCode,
                          onSave: (code) => _saveSettingsToApi(
                            reviews: code,
                          ),
                        ),
                      ),
                    ]),
                    const SizedBox(height: 20),

                    // Group 3: Notifications
                    _buildSectionHeader(l10n.notificationsSection),
                    _buildCardGroup([
                      _buildSwitchRow(
                        icon: Icons.confirmation_number_outlined,
                        label: l10n.couponsAndOffers,
                        value: _couponNotifications,
                        isUpdating: _updatingSwitchKey == 'coupons',
                        onChanged: (val) async {
                          if (_updatingSwitchKey != null) return;
                          setState(() => _updatingSwitchKey = 'coupons');
                          await _saveSettingsToApi(
                            couponsAndOffers: val,
                            showSuccessSnackBar: false,
                          );
                          if (mounted) {
                            setState(() => _updatingSwitchKey = null);
                          }
                        },
                      ),
                      _buildDivider(),
                      _buildSwitchRow(
                        icon: Icons.card_membership_rounded,
                        label: l10n.rewardsAndGiveaways,
                        value: _rewardNotifications,
                        isUpdating: _updatingSwitchKey == 'rewards',
                        onChanged: (val) async {
                          if (_updatingSwitchKey != null) return;
                          setState(() => _updatingSwitchKey = 'rewards');
                          await _saveSettingsToApi(
                            rewardsAndGiveaways: val,
                            showSuccessSnackBar: false,
                          );
                          if (mounted) {
                            setState(() => _updatingSwitchKey = null);
                          }
                        },
                      ),
                      _buildDivider(),
                      _buildSwitchRow(
                        icon: Icons.people_outline_rounded,
                        label: l10n.friendsAndReviews,
                        value: _socialNotifications,
                        isUpdating: _updatingSwitchKey == 'friends',
                        onChanged: (val) async {
                          if (_updatingSwitchKey != null) return;
                          setState(() => _updatingSwitchKey = 'friends');
                          await _saveSettingsToApi(
                            friendsAndReviews: val,
                            showSuccessSnackBar: false,
                          );
                          if (mounted) {
                            setState(() => _updatingSwitchKey = null);
                          }
                        },
                      ),
                    ]),
                    const SizedBox(height: 20),

                    // Group 4: Support & legal
                    _buildSectionHeader(l10n.supportAndLegal),
                    _buildCardGroup([
                      _buildRow(
                        icon: Icons.help_outline_rounded,
                        label: l10n.helpAndContactSupport,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => StaticPageView(
                                pageType: 'HELP_SUPPORT',
                                fallbackTitle: l10n.helpAndContactSupport,
                                staticPageRepository:
                                    widget.staticPageRepository,
                              ),
                            ),
                          );
                        },
                      ),
                      _buildDivider(),
                      _buildRow(
                        icon: Icons.description_outlined,
                        label: l10n.privacyPolicy,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => StaticPageView(
                                pageType: 'PRIVACY_POLICY',
                                fallbackTitle: l10n.privacyPolicy,
                                staticPageRepository:
                                    widget.staticPageRepository,
                              ),
                            ),
                          );
                        },
                      ),
                      _buildDivider(),
                      _buildRow(
                        icon: Icons.description_outlined,
                        label: l10n.termsAndConditions,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => StaticPageView(
                                pageType: 'TERMS_CONDITIONS',
                                fallbackTitle: l10n.termsAndConditions,
                                staticPageRepository:
                                    widget.staticPageRepository,
                              ),
                            ),
                          );
                        },
                      ),
                    ]),
                    const SizedBox(height: 20),

                    // Group 5: Danger Log out
                    _buildCardGroup([
                      ListTile(
                        onTap: _confirmLogout,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 2,
                        ),
                        leading: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE8E0),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.logout_rounded,
                            size: 20,
                            color: Color(0xFFFE552E),
                          ),
                        ),
                        title: Text(
                          l10n.logOutButton,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFFFE552E),
                          ),
                        ),
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.muted,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildCardGroup(List<Widget> children) {
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(height: 1, thickness: 1, color: AppColors.line);
  }

  Widget _buildRow({
    required IconData icon,
    required String label,
    String? value,
    VoidCallback? onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: AppColors.navy),
      ),
      title: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.navy,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (value != null) ...[
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: AppColors.text,
              ),
            ),
            const SizedBox(width: 6),
          ],
          const Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: AppColors.muted,
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchRow({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool isUpdating = false,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: AppColors.navy),
      ),
      title: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: AppColors.navy,
        ),
      ),
      trailing: isUpdating
          ? const SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: AppColors.coral,
              ),
            )
          : Switch(
              value: value,
              onChanged: onChanged,
              activeThumbColor: Colors.white,
              activeTrackColor: AppColors.coral,
              inactiveThumbColor: Colors.white,
              inactiveTrackColor: const Color(0xFFE5E7EB),
              trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
              trackOutlineWidth: WidgetStateProperty.all(0),
            ),
    );
  }

  void _showVisibilitySheet({
    required String title,
    required String description,
    required String currentCode,
    required Future<bool> Function(String) onSave,
  }) {
    String tempSelected = currentCode;
    bool isSaving = false;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Handle
                    Center(
                      child: Container(
                        width: 36,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD1D5DB),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Head
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 18),

                    // Option: Private
                    _buildVisibilityOption(
                      icon: Icons.lock_outline_rounded,
                      title: context.l10n.visibilityPrivate,
                      subtitle: context.l10n.visibilityPrivateSub,
                      isSelected: tempSelected == 'PRIVATE',
                      onTap: isSaving
                          ? () {}
                          : () {
                              setSheetState(() => tempSelected = 'PRIVATE');
                            },
                    ),
                    const SizedBox(height: 10),

                    // Option: Friends only
                    _buildVisibilityOption(
                      icon: Icons.people_outline_rounded,
                      title: context.l10n.visibilityFriends,
                      subtitle: context.l10n.visibilityFriendsSub,
                      isSelected: tempSelected == 'FRIENDS_ONLY',
                      onTap: isSaving
                          ? () {}
                          : () {
                              setSheetState(
                                () => tempSelected = 'FRIENDS_ONLY',
                              );
                            },
                    ),
                    const SizedBox(height: 10),

                    // Option: Public
                    _buildVisibilityOption(
                      icon: Icons.language_rounded,
                      title: context.l10n.visibilityPublic,
                      subtitle: context.l10n.visibilityPublicSub,
                      isSelected: tempSelected == 'PUBLIC',
                      onTap: isSaving
                          ? () {}
                          : () {
                              setSheetState(() => tempSelected = 'PUBLIC');
                            },
                    ),
                    const SizedBox(height: 22),

                    // Done Button
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isSaving
                            ? null
                            : () async {
                                setSheetState(() => isSaving = true);
                                final ok = await onSave(tempSelected);
                                if (!ctx.mounted) return;
                                if (ok) {
                                  Navigator.of(ctx).pop();
                                } else {
                                  setSheetState(() => isSaving = false);
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.coral,
                          disabledBackgroundColor:
                              AppColors.coral.withValues(alpha: 0.85),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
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
                                context.l10n.done,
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

  Widget _buildVisibilityOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.cream : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? AppColors.coral : AppColors.line,
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppColors.coral : AppColors.navy,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? AppColors.coral : Colors.white,
                border: Border.all(
                  color: isSelected ? AppColors.coral : AppColors.line,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Center(
                      child: Icon(Icons.check, size: 14, color: Colors.white),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageSelector() {
    String selectedCode = 'en';
    try {
      selectedCode = context.read<LanguageBloc>().state.selectedLanguage;
    } catch (_) {}

    final languageOptions = [
      {'code': 'en', 'name': 'English'},
      {'code': 'hu', 'name': 'Magyar (Hungarian)'},
    ];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: languageOptions.map((opt) {
                final name = opt['name']!;
                final code = opt['code']!;
                final isSelected = selectedCode == code;
                return ListTile(
                  title: Text(
                    name,
                    style: GoogleFonts.poppins(
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? AppColors.coral : AppColors.navy,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: AppColors.coral)
                      : null,
                  onTap: () {
                    try {
                      context.read<LanguageBloc>().add(LanguageSelected(code));
                    } catch (_) {}
                    Navigator.of(ctx).pop();
                    _saveSettingsToApi(language: code);
                  },
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }

  void _confirmLogout() {
    LogoutBloc logoutBloc;
    try {
      logoutBloc = context.read<LogoutBloc>();
    } catch (_) {
      logoutBloc = LogoutBloc();
    }

    final parentContext = context;

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) {
        return BlocProvider.value(
          value: logoutBloc,
          child: BlocConsumer<LogoutBloc, LogoutState>(
            listener: (consumerCtx, state) {
              if (state is LogoutSuccess) {
                Navigator.of(dialogCtx).pop();
                ScaffoldMessenger.of(parentContext).showSnackBar(
                  SnackBar(
                    duration: const Duration(seconds: 2),
                    content: Text(
                      LocalizedMessages.get(parentContext, state.message),
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                    backgroundColor: const Color(0xFF1F7A45),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );
                Navigator.of(parentContext).pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (route) => false,
                );
              } else if (state is LogoutFailure) {
                Navigator.of(dialogCtx).pop();
                ScaffoldMessenger.of(parentContext).showSnackBar(
                  SnackBar(
                    duration: const Duration(seconds: 2),
                    content: Text(
                      LocalizedMessages.get(parentContext, state.message),
                      style: GoogleFonts.poppins(color: Colors.white),
                    ),
                    backgroundColor: const Color(0xFFE03131),
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                );

                if (state.sessionCleared || state.statusCode == 401) {
                  // If token expired/invalid (401), session is cleared and redirected to Login
                  Navigator.of(parentContext).pushNamedAndRemoveUntil(
                    AppRoutes.login,
                    (route) => false,
                  );
                }
              }
            },
            builder: (consumerCtx, state) {
              final isLoading = state is LogoutLoading;

              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: Text(
                  parentContext.l10n.logOutTitle,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                content: Text(
                  parentContext.l10n.logOutConfirmation,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.text,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed:
                        isLoading ? null : () => Navigator.of(dialogCtx).pop(),
                    child: Text(
                      parentContext.l10n.cancel,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        color: isLoading ? AppColors.muted : AppColors.text,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: isLoading
                        ? null
                        : () {
                            logoutBloc.add(const LogoutRequested());
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFE552E),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            parentContext.l10n.logOutButton,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
