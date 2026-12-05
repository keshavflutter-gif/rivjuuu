import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../core/api/api_endpoints.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_router.dart';
import '../../../core/storage/token_storage_service.dart';
import '../../../core/widgets/app_top_snack_bar.dart';
import '../../../data/models/restaurant/restaurant_category_model.dart';
import '../../../data/models/restaurant/restaurant_profile_model.dart';
import '../../../data/repositories/restaurant/restaurant_profile_repository.dart';
import '../../restaurant_registration/location/models/picked_location_model.dart';
import '../../restaurant_registration/location/service/location_picker_service.dart';

/// Restaurant Profile Management Page matching profile-manage.html & profile-edit.html
class RestaurantProfileManagePage extends StatefulWidget {
  final RestaurantProfileRepository? restaurantProfileRepository;
  final LocationPickerService? locationPickerService;

  const RestaurantProfileManagePage({
    super.key,
    this.restaurantProfileRepository,
    this.locationPickerService,
  });

  @override
  State<RestaurantProfileManagePage> createState() =>
      _RestaurantProfileManagePageState();
}

class _RestaurantProfileManagePageState
    extends State<RestaurantProfileManagePage> {
  late final RestaurantProfileRepository _repository;
  late final LocationPickerService _locationService;

  bool _isLoading = true;
  bool _isLoadingCategories = false;
  bool _isFetchingLocation = false;
  bool _isUpdatingCover = false;
  bool _isUpdatingProfileImage = false;
  bool _isUploadingGallery = false;
  List<RestaurantCategoryModel> _categories = [];

  // State for editable profile information
  String _restaurantName = '';
  String _category = '';
  String _categoryId = '';
  String _description = '';
  String _address = '';
  String _city = '';
  String _postalCode = '';
  String _countryCode = '';
  double? _latitude;
  double? _longitude;
  String _phone = '';
  String _coverImageUrl = '';
  String _profileImageUrl = '';
  String _approvalStatus = 'APPROVED';
  int _completeness = 85;
  String _completenessMessage = '';
  final String _coverAsset = 'assets/interior.jpg';

  final List<RestaurantProfileImageItem> _galleryImages = [];

  @override
  void initState() {
    super.initState();
    _repository = widget.restaurantProfileRepository ??
        DefaultRestaurantProfileRepository();
    _locationService =
        widget.locationPickerService ?? DeviceLocationPickerService();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      final storage = await TokenStorageService.getInstance();
      final userData = await storage.getUserData();
      final token = await storage.getAccessToken();

      if (mounted) {
        setState(() {
          final storedName = userData['restaurantName']?.trim() ?? '';
          final storedCat = userData['restaurantCategory']?.trim() ?? '';
          final storedCatId = userData['restaurantCategoryId']?.trim() ?? '';
          final storedAddr = userData['restaurantAddress']?.trim() ?? '';
          final storedCity = userData['restaurantCity']?.trim() ?? '';
          final storedStatus =
              userData['restaurantApprovalStatus']?.trim() ?? '';
          final storedPhone = userData['phone']?.trim() ?? '';

          if (storedName.isNotEmpty) _restaurantName = storedName;
          if (storedCat.isNotEmpty) _category = storedCat;
          if (storedCatId.isNotEmpty) _categoryId = storedCatId;
          if (storedAddr.isNotEmpty) _address = storedAddr;
          if (storedCity.isNotEmpty) _city = storedCity;
          if (storedStatus.isNotEmpty) _approvalStatus = storedStatus;
          if (storedPhone.isNotEmpty) _phone = storedPhone;
        });
      }

      // Fetch categories (GET /restaurant-category) & live restaurant detail (GET /restaurant/{id}?locale=en)
      final categoriesFuture = _loadCategories();
      final restaurantId = userData['restaurantId']?.trim() ?? '';
      if (token != null &&
          token.trim().isNotEmpty &&
          restaurantId.isNotEmpty) {
        try {
          if (!mounted) return;
          final locale =
              Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
          final profile = await _repository.getRestaurantDetail(
            restaurantId: restaurantId,
            authToken: token,
            locale: locale,
          );
          if (profile != null && mounted) {
            _applyProfileData(profile);
          }
        } catch (_) {
          // Keep logged-in TokenStorageService details if GET /restaurant/{id} fails
        }
      }
      await categoriesFuture;
      await _precacheProfileImages();
      if (mounted &&
          (_latitude == null ||
              _longitude == null ||
              _address.trim().isEmpty)) {
        _fetchCurrentLocation();
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _resolveImageUrl(String raw) {
    final url = raw.trim();
    if (url.isEmpty) return '';
    if (url.startsWith('/uploads/')) {
      return '${ApiEndpoints.baseUrl}$url';
    }
    if (url.startsWith('uploads/')) {
      return '${ApiEndpoints.baseUrl}/$url';
    }
    return url;
  }

  Future<void> _precacheProfileImages() async {
    if (!mounted) return;
    final futures = <Future<void>>[];

    final coverUrl = _resolveImageUrl(_coverImageUrl);
    if (coverUrl.startsWith('http://') || coverUrl.startsWith('https://')) {
      futures.add(
        precacheImage(
          ResizeImage.resizeIfNeeded(900, null, NetworkImage(coverUrl)),
          context,
        ).catchError((_) {}),
      );
    }

    final profileUrl = _resolveImageUrl(_profileImageUrl);
    if (profileUrl.startsWith('http://') || profileUrl.startsWith('https://')) {
      futures.add(
        precacheImage(
          ResizeImage.resizeIfNeeded(256, null, NetworkImage(profileUrl)),
          context,
        ).catchError((_) {}),
      );
    }

    if (futures.isEmpty) return;
    try {
      await Future.wait(futures).timeout(const Duration(seconds: 6));
    } catch (_) {
      // Proceed to render screen if image precache times out or fails
    }
  }

  Future<void> _fetchCurrentLocation() async {
    if (_isFetchingLocation) return;
    if (mounted) setState(() => _isFetchingLocation = true);
    try {
      final pos = await _locationService.getCurrentGpsPosition();
      if (!mounted) return;
      if (pos.hasCoordinates) {
        final lat = pos.latitude!;
        final lng = pos.longitude!;
        final geo = await _locationService.reverseGeocode(lat, lng);
        if (!mounted) return;
        setState(() {
          _latitude ??= lat;
          _longitude ??= lng;
          if (_address.trim().isEmpty) {
            final resolvedAddr = geo?.fullAddress ?? geo?.address;
            if (resolvedAddr != null && resolvedAddr.trim().isNotEmpty) {
              _address = resolvedAddr.trim();
            } else {
              _address =
                  '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
            }
          }
          if (_city.trim().isEmpty &&
              geo?.city != null &&
              geo!.city!.trim().isNotEmpty) {
            _city = geo.city!.trim();
          }
          if (_postalCode.trim().isEmpty &&
              geo?.postalCode != null &&
              geo!.postalCode!.trim().isNotEmpty) {
            _postalCode = geo.postalCode!.trim();
          }
          if (_countryCode.trim().isEmpty &&
              geo?.countryCode != null &&
              geo!.countryCode!.trim().isNotEmpty) {
            _countryCode = geo.countryCode!.trim();
          }
        });
      }
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  Future<void> _loadCategories() async {
    if (_isLoadingCategories) return;
    if (mounted) setState(() => _isLoadingCategories = true);
    try {
      final list = await _repository.getCategories();
      if (mounted) {
        setState(() {
          _categories = list;
          _isLoadingCategories = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingCategories = false);
    }
  }

  void _applyProfileData(RestaurantProfileData data) {
    setState(() {
      if (data.restaurantName.isNotEmpty) {
        _restaurantName = data.restaurantName;
      } else if (data.name.isNotEmpty) {
        _restaurantName = data.name;
      }
      if (data.description.isNotEmpty) _description = data.description;
      if (data.categoryId.isNotEmpty) _categoryId = data.categoryId;
      if (data.category != null && data.category!.name.isNotEmpty) {
        _category = data.category!.name;
      } else if (data.categories.isNotEmpty &&
          data.categories.first.name.isNotEmpty) {
        _category = data.categories.first.name;
        if (_categoryId.isEmpty) _categoryId = data.categories.first.id;
      }
      if (data.address.isNotEmpty) {
        _address = data.address;
      } else if (data.addressLine.isNotEmpty) {
        _address = data.addressLine;
      }
      if (data.city.isNotEmpty) _city = data.city;
      if (data.postalCode.isNotEmpty) _postalCode = data.postalCode;
      if (data.countryCode.isNotEmpty) _countryCode = data.countryCode;
      if (data.latitude != null) _latitude = data.latitude;
      if (data.longitude != null) _longitude = data.longitude;
      if (data.phone.isNotEmpty) _phone = data.phone;
      if (data.approvalStatus.isNotEmpty) _approvalStatus = data.approvalStatus;
      if (data.coverImageUrl.isNotEmpty) {
        _coverImageUrl = data.coverImageUrl;
      } else if (data.coverImage.isNotEmpty) {
        _coverImageUrl = data.coverImage;
      }
      if (data.profileImageUrl.isNotEmpty) {
        _profileImageUrl = data.profileImageUrl;
      } else if (data.profileImage.isNotEmpty) {
        _profileImageUrl = data.profileImage;
      }
      final apiImages = data.galleryImages.isNotEmpty
          ? data.galleryImages
              .where((e) => e.imageUrl.trim().isNotEmpty)
              .toList()
          : data.images
              .where((e) => e.imageUrl.trim().isNotEmpty)
              .toList();
      if (apiImages.isNotEmpty) {
        _galleryImages
          ..clear()
          ..addAll(apiImages);
      }
      if (data.completeness != null) {
        _completeness = data.completeness!.percentage;
        _completenessMessage = data.completeness!.message;
      }
    });
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'R';
    if (parts.length > 1 && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
  }

  String _formatStatusLabel(String status) {
    final lower = status.trim().toLowerCase();
    if (lower.isEmpty) return 'Approved';
    return '${lower[0].toUpperCase()}${lower.substring(1)}';
  }

  static TextStyle _poppins({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Column(
          children: [
            // Top App Bar (.bar, style="padding-top: 4px") matching profile-manage.html
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.pop(context);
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
                      'Restaurant profile',
                      textAlign: TextAlign.center,
                      style: _poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                  ),
                  const SizedBox(width: 42),
                ],
              ),
            ),

            // Scrollable Content
            Expanded(
              child: _isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.coral,
                      ),
                    )
                  : SingleChildScrollView(
                physics: const ClampingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Cover & Logo Header
                    _buildCoverAndHeader(),

                    const SizedBox(height: 14),

                    // Profile Completeness Card
                    _buildCompletenessCard(),

                    const SizedBox(height: 12),

                    // Basic Information Card
                    _buildBasicInfoCard(),

                    const SizedBox(height: 12),

                    // Location Card
                    _buildLocationCard(),

                    const SizedBox(height: 12),

                    // Images Gallery Card
                    _buildImagesCard(),

                    const SizedBox(height: 16),

                    // "View as customer" Button (.btn.btn--ghost)
                    _buildViewAsCustomerButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Cover Image and Overlapping Logo + Restaurant Name (.cover, .pm-head)
  Widget _buildCoverAndHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          clipBehavior: Clip.none,
          children: [
            // Cover container
            Container(
              height: 170,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: const Color(0xFF2E4A3A),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: _buildCoverImageWidget(),
                  ),

                  // "Change cover" pill button (.cover__edit)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: _isUpdatingCover ? null : _onPickCoverImage,
                      child: Container(
                        height: 32,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.94),
                          borderRadius: BorderRadius.circular(999),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.08),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_isUpdatingCover)
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.coral,
                                ),
                              )
                            else
                              const Icon(
                                LucideIcons.camera,
                                size: 15,
                                color: AppColors.navy,
                              ),
                            const SizedBox(width: 6),
                            Text(
                              'Change cover',
                              style: _poppins(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.navy,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Logo box (.pm-logo: 64x64, r=18, border 4px cream, bg #2e4a3a)
            Positioned(
              left: 14,
              bottom: -32,
              child: GestureDetector(
                onTap: _isUpdatingProfileImage ? null : _onPickProfileImage,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2E4A3A),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AppColors.cream, width: 4),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: _buildProfileLogoWidget(),
                      ),
                    ),
                    Positioned(
                      right: -4,
                      bottom: -4,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: AppColors.coral,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Center(
                          child: _isUpdatingProfileImage
                              ? const SizedBox(
                                  width: 10,
                                  height: 10,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 1.8,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  LucideIcons.camera,
                                  size: 11,
                                  color: Colors.white,
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        // Text placed completely below cover, to the right of the overlapping logo
        Padding(
          padding: const EdgeInsets.fromLTRB(90, 8, 14, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _restaurantName.isNotEmpty ? _restaurantName : 'Restaurant',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _poppins(
                  fontSize: 18,
                  height: 1.3,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '${_category.isNotEmpty ? _category : 'Category'} · ${_formatStatusLabel(_approvalStatus)}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: _poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Profile completeness card (.complete, .bar8)
  Widget _buildCompletenessCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Profile completeness',
                style: _poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.navy,
                ),
              ),
              Text(
                '$_completeness%',
                style: _poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.coral,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Progress bar (.bar8)
          Container(
            height: 7,
            decoration: BoxDecoration(
              color: const Color(0xFFF1ECE2),
              borderRadius: BorderRadius.circular(4),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: (_completeness / 100).clamp(0.0, 1.0),
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.coral,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),

          Text(
            _completenessMessage.isNotEmpty
                ? _completenessMessage
                : (_completeness >= 100
                    ? 'Your profile is complete!'
                    : 'Add 3 more gallery photos to reach 100%.'),
            style: _poppins(
              fontSize: 12,
              fontWeight: FontWeight.w400,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }

  /// Basic information card (.sec-card, .kv)
  Widget _buildBasicInfoCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Basic information',
                style: _poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              GestureDetector(
                onTap: _showEditBasicInfoSheet,
                child: Text(
                  'Edit',
                  style: _poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.coral,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Key-Values
          _buildKeyValue('Restaurant name', _restaurantName),
          const SizedBox(height: 10),
          _buildKeyValue('Category', _category),
          const SizedBox(height: 10),
          _buildKeyValue('Description', _description),
        ],
      ),
    );
  }

  /// Location card with live Google Map / vector minimap (.sec-card, .minimap, .kv)
  Widget _buildLocationCard() {
    final hasCoords = _latitude != null && _longitude != null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    'Location',
                    style: _poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  if (_isFetchingLocation) ...[
                    const SizedBox(width: 8),
                    const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.coral,
                      ),
                    ),
                  ],
                ],
              ),
              GestureDetector(
                onTap: _openMapLocationPicker,
                child: Text(
                  'Edit',
                  style: _poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.coral,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Live Google Map preview when coordinates exist, else vector minimap
          GestureDetector(
            onTap: _openMapLocationPicker,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                height: 120,
                width: double.infinity,
                child: hasCoords
                    ? GoogleMap(
                        key: ValueKey('$_latitude,$_longitude'),
                        initialCameraPosition: CameraPosition(
                          target: LatLng(_latitude!, _longitude!),
                          zoom: 15,
                        ),
                        markers: {
                          Marker(
                            markerId: const MarkerId('restaurant_profile_loc'),
                            position: LatLng(_latitude!, _longitude!),
                          ),
                        },
                        zoomControlsEnabled: false,
                        scrollGesturesEnabled: false,
                        zoomGesturesEnabled: false,
                        rotateGesturesEnabled: false,
                        tiltGesturesEnabled: false,
                        myLocationButtonEnabled: false,
                        mapToolbarEnabled: false,
                        onTap: (_) => _openMapLocationPicker(),
                      )
                    : CustomPaint(
                        painter: _MinimapPainter(),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          _buildKeyValue(
            'Address',
            _address.isNotEmpty
                ? _address
                : (_isFetchingLocation
                    ? 'Fetching current location...'
                    : 'Tap Edit to select location'),
          ),
        ],
      ),
    );
  }

  Future<void> _openMapLocationPicker() async {
    HapticFeedback.lightImpact();
    final picked = await Navigator.of(context).pushNamed<PickedLocation>(
      AppRoutes.selectRestaurantLocation,
      arguments: <String, double?>{
        'latitude': _latitude,
        'longitude': _longitude,
      },
    );
    if (picked == null || !mounted) return;

    setState(() {
      _latitude = picked.latitude;
      _longitude = picked.longitude;
      if (picked.fullAddress != null && picked.fullAddress!.trim().isNotEmpty) {
        _address = picked.fullAddress!.trim();
      } else if (picked.address != null && picked.address!.trim().isNotEmpty) {
        _address = picked.address!.trim();
      } else {
        _address =
            '${picked.latitude.toStringAsFixed(5)}, ${picked.longitude.toStringAsFixed(5)}';
      }
      if (picked.city != null && picked.city!.trim().isNotEmpty) {
        _city = picked.city!.trim();
      }
      if (picked.postalCode != null && picked.postalCode!.trim().isNotEmpty) {
        _postalCode = picked.postalCode!.trim();
      }
      if (picked.countryCode != null && picked.countryCode!.trim().isNotEmpty) {
        _countryCode = picked.countryCode!.trim();
      }
    });

    await _submitRestaurantUpdate(address: _address);
  }

  /// Images card with gallery and add button (.sec-card, .gallery)
  Widget _buildImagesCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Images',
                style: _poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy,
                ),
              ),
              GestureDetector(
                onTap: _showManageImagesSheet,
                child: Text(
                  'Manage',
                  style: _poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.coral,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Horizontal Gallery (clipped strictly inside the card)
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              height: 76,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                clipBehavior: Clip.hardEdge,
                itemCount: _galleryImages.length + 1,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  if (index < _galleryImages.length) {
                    return Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: AppColors.cardBg,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: _buildGalleryImageWidget(
                        _galleryImages[index].imageUrl,
                        size: 76,
                      ),
                    );
                  }

                  // Add photo button (.gallery button)
                  return GestureDetector(
                    onTap: _isUploadingGallery ? null : _addPhoto,
                    child: Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: AppColors.cream,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: CustomPaint(
                        painter: _DashedBorderPainter(
                          color: const Color(0xFFD8CFBF),
                          strokeWidth: 1.5,
                          dashLength: 5,
                          dashGap: 4,
                          borderRadius: 12,
                        ),
                        child: Center(
                          child: _isUploadingGallery
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: AppColors.coral,
                                  ),
                                )
                              : const Icon(
                                  LucideIcons.plus,
                                  size: 24,
                                  color: AppColors.coral,
                                ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// "View as customer" Button (.btn.btn--ghost)
  Widget _buildViewAsCustomerButton() {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              LucideIcons.eye,
              size: 20,
              color: AppColors.navy,
            ),
            const SizedBox(width: 8),
            Text(
              'View as customer',
              style: _poppins(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
                color: AppColors.navy,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Key-value component (.kv)
  Widget _buildKeyValue(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: _poppins(
            fontSize: 12,
            fontWeight: FontWeight.w400,
            color: AppColors.text,
            height: 1.35,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: _poppins(
            fontSize: 13.5,
            fontWeight: FontWeight.w400,
            color: AppColors.navy,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // BOTTOM SHEETS & ACTIONS
  // ============================================================

  /// Edit Basic Information bottom sheet matching profile-edit.html
  void _showEditBasicInfoSheet() {
    HapticFeedback.lightImpact();

    final nameController = TextEditingController(text: _restaurantName);
    final descController = TextEditingController(text: _description);
    String selectedCategoryId = _categoryId;
    String selectedCategoryName = _category;
    bool isSaving = false;

    if (_categories.isEmpty && !_isLoadingCategories) {
      _loadCategories();
    }

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetContext, setModalState) {
            final currentLocale =
                Localizations.maybeLocaleOf(sheetContext)?.languageCode ?? 'en';

            // Ensure selectedCategoryId matches one of the loaded categories if possible
            if (_categories.isNotEmpty) {
              final hasMatch = _categories.any((c) => c.id == selectedCategoryId);
              if (!hasMatch) {
                final nameMatch = _categories.firstWhere(
                  (c) =>
                      c.name.toLowerCase() ==
                          selectedCategoryName.toLowerCase() ||
                      c.localizedName(currentLocale).toLowerCase() ==
                          selectedCategoryName.toLowerCase(),
                  orElse: () => _categories.first,
                );
                selectedCategoryId = nameMatch.id;
                selectedCategoryName = nameMatch.localizedName(currentLocale);
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
                child: SafeArea(
                  top: false,
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Handle bar
                        Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: AppColors.line,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),

                        // Header with close button
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Basic information',
                              style: _poppins(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pop(ctx),
                              child: Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: AppColors.line),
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

                        const SizedBox(height: 18),

                        // Field 1: Restaurant name
                        _buildFieldLabel('Restaurant name'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: nameController,
                          style: _poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: AppColors.navy,
                          ),
                          decoration: _buildInputDecoration(
                            hintText: 'Enter restaurant name',
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Field 2: Category dropdown (from GET /restaurant-category)
                        _buildFieldLabel('Category'),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.line),
                          ),
                          child: _isLoadingCategories && _categories.isEmpty
                              ? const SizedBox(
                                  height: 48,
                                  child: Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.coral,
                                      ),
                                    ),
                                  ),
                                )
                              : DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value: _categories.any(
                                            (c) => c.id == selectedCategoryId)
                                        ? selectedCategoryId
                                        : (_categories.isNotEmpty
                                            ? _categories.first.id
                                            : null),
                                    hint: Text(
                                      selectedCategoryName.isNotEmpty
                                          ? selectedCategoryName
                                          : 'Select category',
                                      style: _poppins(
                                        fontSize: 14,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                    isExpanded: true,
                                    icon: const Icon(
                                      LucideIcons.chevronDown,
                                      color: AppColors.navy,
                                    ),
                                    style: _poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.navy,
                                    ),
                                    items: _categories.map((cat) {
                                      return DropdownMenuItem<String>(
                                        value: cat.id,
                                        child: Text(
                                          cat.localizedName(currentLocale),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        final picked = _categories.firstWhere(
                                          (c) => c.id == val,
                                        );
                                        setModalState(() {
                                          selectedCategoryId = picked.id;
                                          selectedCategoryName =
                                              picked.localizedName(
                                                  currentLocale);
                                        });
                                      }
                                    },
                                  ),
                                ),
                        ),

                        const SizedBox(height: 14),

                        // Field 3: Description
                        _buildFieldLabel('Description'),
                        const SizedBox(height: 6),
                        TextField(
                          controller: descController,
                          maxLines: 3,
                          style: _poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: AppColors.navy,
                          ),
                          decoration: _buildInputDecoration(
                            hintText: 'Describe your restaurant',
                          ),
                        ),

                        const SizedBox(height: 22),

                        // Save changes button (.btn)
                        SizedBox(
                          height: 50,
                          child: ElevatedButton(
                            onPressed: isSaving
                                ? null
                                : () async {
                                    final name = nameController.text.trim();
                                    final desc = descController.text.trim();
                                    if (name.isEmpty) return;

                                    setModalState(() => isSaving = true);
                                    final ok = await _submitRestaurantUpdate(
                                      restaurantName: name,
                                      categoryId: selectedCategoryId,
                                      categoryName: selectedCategoryName,
                                      description: desc,
                                    );

                                    if (!ctx.mounted) return;
                                    if (ok) {
                                      Navigator.pop(ctx);
                                    } else {
                                      setModalState(() => isSaving = false);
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
                                    'Save changes',
                                    style: _poppins(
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
              ),
            );
          },
        );
      },
    );
  }

  Future<bool> _submitRestaurantUpdate({
    String? restaurantName,
    String? categoryId,
    String? categoryName,
    String? description,
    String? address,
    String? coverImage,
    String? profileImage,
    List<String>? images,
  }) async {
    final request = UpdateRestaurantProfileRequest(
      restaurantName: restaurantName ?? _restaurantName,
      categoryId: categoryId ?? _categoryId,
      address: address ?? _address,
      city: _city,
      postalCode: _postalCode,
      countryCode: _countryCode,
      latitude: _latitude,
      longitude: _longitude,
      description: description ?? _description,
      phone: _phone,
      coverImage: coverImage ?? _coverImageUrl,
      profileImage: profileImage ?? _profileImageUrl,
      images: images ?? const [],
    );

    try {
      final storage = await TokenStorageService.getInstance();
      final token = await storage.getAccessToken();

      if (token == null || token.trim().isEmpty) {
        if (mounted) {
          setState(() {
            _restaurantName = request.restaurantName;
            if (request.categoryId.isNotEmpty) _categoryId = request.categoryId;
            if (categoryName != null && categoryName.isNotEmpty) {
              _category = categoryName;
            }
            _description = request.description;
            _address = request.address;
            if (coverImage != null && coverImage.isNotEmpty) {
              _coverImageUrl = coverImage;
            }
            if (profileImage != null && profileImage.isNotEmpty) {
              _profileImageUrl = profileImage;
            }
          });
        }
        return true;
      }

      final response = await _repository.updateProfile(
        authToken: token,
        request: request,
      );

      if (!mounted) return false;

      if (response.data != null) {
        _applyProfileData(response.data!);
        if (coverImage != null &&
            coverImage.isNotEmpty &&
            _coverImageUrl.isEmpty) {
          setState(() => _coverImageUrl = coverImage);
        }
        if (profileImage != null &&
            profileImage.isNotEmpty &&
            _profileImageUrl.isEmpty) {
          setState(() => _profileImageUrl = profileImage);
        }
      } else {
        setState(() {
          _restaurantName = request.restaurantName;
          if (request.categoryId.isNotEmpty) _categoryId = request.categoryId;
          if (categoryName != null && categoryName.isNotEmpty) {
            _category = categoryName;
          }
          _description = request.description;
          _address = request.address;
          if (coverImage != null && coverImage.isNotEmpty) {
            _coverImageUrl = coverImage;
          }
          if (profileImage != null && profileImage.isNotEmpty) {
            _profileImageUrl = profileImage;
          }
        });
      }

      showTopSnackBar(
        context,
        message: response.message.isNotEmpty
            ? response.message
            : 'Restaurant profile updated successfully',
        isSuccess: true,
      );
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

  Widget _buildCoverImageWidget() {
    Widget fallback() => Image.asset(
          _coverAsset,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            color: const Color(0xFF2E4A3A),
            child: const Center(
              child: Icon(
                LucideIcons.utensils,
                size: 48,
                color: Colors.white38,
              ),
            ),
          ),
        );

    final url = _resolveImageUrl(_coverImageUrl);
    if (url.isEmpty) return fallback();
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        cacheWidth: 900,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Colors.white70,
            ),
          );
        },
        errorBuilder: (_, _, _) => fallback(),
      );
    }
    return Image.file(
      File(url),
      fit: BoxFit.cover,
      cacheWidth: 900,
      errorBuilder: (_, _, _) => fallback(),
    );
  }

  Widget _buildProfileLogoWidget() {
    Widget fallback() => Center(
          child: Text(
            _getInitials(_restaurantName),
            style: _poppins(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        );

    final url = _resolveImageUrl(_profileImageUrl);
    if (url.isEmpty) return fallback();
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        width: 64,
        height: 64,
        cacheWidth: 256,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white70,
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => fallback(),
      );
    }
    return Image.file(
      File(url),
      fit: BoxFit.cover,
      width: 64,
      height: 64,
      cacheWidth: 256,
      errorBuilder: (_, _, _) => fallback(),
    );
  }

  Future<void> _onPickCoverImage() async {
    HapticFeedback.lightImpact();
    try {
      final picked = await FilePicker.pickFile(type: FileType.image);
      final path = picked?.path;
      if (path == null || path.trim().isEmpty || !mounted) return;

      setState(() {
        _coverImageUrl = path;
        _isUpdatingCover = true;
      });
      await _submitRestaurantUpdate(coverImage: path);
    } catch (_) {
      if (mounted) {
        showTopSnackBar(
          context,
          message: 'Failed to pick cover image',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingCover = false);
      }
    }
  }

  Future<void> _onPickProfileImage() async {
    HapticFeedback.lightImpact();
    try {
      final picked = await FilePicker.pickFile(type: FileType.image);
      final path = picked?.path;
      if (path == null || path.trim().isEmpty || !mounted) return;

      setState(() {
        _profileImageUrl = path;
        _isUpdatingProfileImage = true;
      });
      await _submitRestaurantUpdate(profileImage: path);
    } catch (_) {
      if (mounted) {
        showTopSnackBar(
          context,
          message: 'Failed to pick profile image',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUpdatingProfileImage = false);
      }
    }
  }

  Widget _buildGalleryImageWidget(String pathOrUrl, {double size = 76}) {
    Widget fallback() => Container(
          width: size,
          height: size,
          color: AppColors.cardBg,
          child: const Center(
            child: Icon(LucideIcons.image, color: AppColors.muted),
          ),
        );

    String url = pathOrUrl.trim();
    if (url.isEmpty) return fallback();
    if (url.startsWith('/uploads/')) {
      url = '${ApiEndpoints.baseUrl}$url';
    } else if (url.startsWith('uploads/')) {
      url = '${ApiEndpoints.baseUrl}/$url';
    }
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Container(
            width: size,
            height: size,
            color: AppColors.cardBg,
            child: const Center(
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.coral,
                ),
              ),
            ),
          );
        },
        errorBuilder: (_, _, _) => fallback(),
      );
    }
    return Image.file(
      File(url),
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => fallback(),
    );
  }

  /// Manage gallery images sheet
  void _showManageImagesSheet() {
    HapticFeedback.lightImpact();
    bool isSheetUpdating = false;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (sheetCtx, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
              child: SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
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
                          'Manage gallery images',
                          style: _poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                        if (isSheetUpdating)
                          const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColors.coral,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_galleryImages.length} images uploaded',
                      style: _poppins(
                        fontSize: 13,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 90,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          clipBehavior: Clip.hardEdge,
                          itemCount: _galleryImages.length + 1,
                          separatorBuilder: (context, index) =>
                              const SizedBox(width: 10),
                          itemBuilder: (context, idx) {
                            if (idx < _galleryImages.length) {
                              final item = _galleryImages[idx];
                              return SizedBox(
                                width: 80,
                                height: 80,
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: _buildGalleryImageWidget(
                                        item.imageUrl,
                                        size: 80,
                                      ),
                                    ),
                                    Positioned(
                                      top: 4,
                                      right: 4,
                                      child: GestureDetector(
                                        onTap: isSheetUpdating
                                            ? null
                                            : () async {
                                                setSheetState(
                                                  () => isSheetUpdating = true,
                                                );
                                                final removed =
                                                    await _deleteGalleryImage(
                                                  idx,
                                                );
                                                if (ctx.mounted) {
                                                  setSheetState(
                                                    () =>
                                                        isSheetUpdating = false,
                                                  );
                                                  if (removed) {
                                                    setSheetState(() {});
                                                  }
                                                }
                                              },
                                        child: Container(
                                          padding: const EdgeInsets.all(3),
                                          decoration: const BoxDecoration(
                                            color: Colors.black54,
                                            shape: BoxShape.circle,
                                          ),
                                          child: const Icon(
                                            LucideIcons.x,
                                            size: 14,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }

                            // Add photo button inside Manage sheet (always visible, including when 0 images)
                            return GestureDetector(
                              onTap: isSheetUpdating
                                  ? null
                                  : () async {
                                      setSheetState(
                                        () => isSheetUpdating = true,
                                      );
                                      await _addPhoto();
                                      if (ctx.mounted) {
                                        setSheetState(
                                          () => isSheetUpdating = false,
                                        );
                                      }
                                    },
                              child: Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: AppColors.cream,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: CustomPaint(
                                  painter: _DashedBorderPainter(
                                    color: const Color(0xFFD8CFBF),
                                    strokeWidth: 1.5,
                                    dashLength: 5,
                                    dashGap: 4,
                                    borderRadius: 12,
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      LucideIcons.plus,
                                      size: 24,
                                      color: AppColors.coral,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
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

  Future<bool> _deleteGalleryImage(int index) async {
    if (index < 0 || index >= _galleryImages.length) return false;
    final target = _galleryImages[index];

    if (target.id.trim().isEmpty) {
      setState(() => _galleryImages.removeAt(index));
      return true;
    }

    try {
      final storage = await TokenStorageService.getInstance();
      final token = await storage.getAccessToken();
      if (token == null || token.trim().isEmpty) {
        if (mounted) {
          setState(() => _galleryImages.removeAt(index));
        }
        return true;
      }

      final response = await _repository.deleteGalleryImage(
        imageId: target.id.trim(),
        authToken: token,
      );
      if (!mounted) return false;

      setState(() {
        _galleryImages.removeWhere((e) => e.id == target.id);
      });
      showTopSnackBar(
        context,
        message: response.message.isNotEmpty
            ? response.message
            : 'Image deleted successfully',
        isSuccess: true,
      );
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

  Future<void> _addPhoto() async {
    HapticFeedback.lightImpact();
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.image,
      );
      final paths = files
          .map((f) => f.path)
          .whereType<String>()
          .where((p) => p.trim().isNotEmpty)
          .toList();
      if (paths.isEmpty || !mounted) return;

      final existingUrls =
          _galleryImages.map((e) => e.imageUrl).toList();
      final newItems = paths
          .map((p) => RestaurantProfileImageItem(imageUrl: p))
          .toList();
      setState(() {
        _galleryImages.addAll(newItems);
        _isUploadingGallery = true;
      });
      await _submitRestaurantUpdate(images: [...existingUrls, ...paths]);
    } catch (_) {
      if (mounted) {
        showTopSnackBar(
          context,
          message: 'Failed to pick gallery image',
          isSuccess: false,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploadingGallery = false);
      }
    }
  }

  Widget _buildFieldLabel(String label) {
    return Text(
      label,
      style: _poppins(
        fontSize: 12.5,
        fontWeight: FontWeight.w500,
        color: AppColors.navy,
      ),
    );
  }

  InputDecoration _buildInputDecoration({required String hintText}) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: _poppins(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: AppColors.text.withValues(alpha: 0.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.coral, width: 1.5),
      ),
    );
  }
}

/// Custom Painter for the Minimap matching profile-manage.html SVG minimap
class _MinimapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Background #ECEEE9
    final bgPaint = Paint()..color = const Color(0xFFECEEE9);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final scaleX = size.width / 350.0;
    final scaleY = size.height / 110.0;

    // Road lines (stroke #FFFFFF, round cap)
    final road1Paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 12 * scaleY
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(-10 * scaleX, 60 * scaleY),
      Offset(360 * scaleX, 44 * scaleY),
      road1Paint,
    );

    final road2Paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 10 * scaleX
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(120 * scaleX, -10 * scaleY),
      Offset(100 * scaleX, 120 * scaleY),
      road2Paint,
    );

    final road3Paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 8 * scaleX
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawLine(
      Offset(260 * scaleX, -10 * scaleY),
      Offset(250 * scaleX, 120 * scaleY),
      road3Paint,
    );

    // Map Pin in Center (x=175, y=33)
    final pinCenterX = 175 * scaleX;
    final pinCenterY = 33 * scaleY;
    final pinRadius = 18.0 * scaleY;

    final pinPaint = Paint()
      ..color = AppColors.coral
      ..style = PaintingStyle.fill;

    // Pin shape
    final pinPath = Path();
    pinPath.moveTo(pinCenterX, pinCenterY + pinRadius + 13 * scaleY);
    pinPath.cubicTo(
      pinCenterX - 10 * scaleX,
      pinCenterY + 18 * scaleY,
      pinCenterX - pinRadius,
      pinCenterY + 10 * scaleY,
      pinCenterX - pinRadius,
      pinCenterY,
    );
    pinPath.arcToPoint(
      Offset(pinCenterX + pinRadius, pinCenterY),
      radius: Radius.circular(pinRadius),
      clockwise: true,
    );
    pinPath.cubicTo(
      pinCenterX + pinRadius,
      pinCenterY + 10 * scaleY,
      pinCenterX + 10 * scaleX,
      pinCenterY + 18 * scaleY,
      pinCenterX,
      pinCenterY + pinRadius + 13 * scaleY,
    );
    pinPath.close();

    canvas.drawPath(pinPath, pinPaint);

    // Inner white circle (r=6.5)
    final whiteDotPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(pinCenterX, pinCenterY), 6.5 * scaleY, whiteDotPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Custom painter for dashed rounded border (.gallery button)
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double dashGap;
  final double borderRadius;

  _DashedBorderPainter({
    required this.color,
    required this.strokeWidth,
    required this.dashLength,
    required this.dashGap,
    required this.borderRadius,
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
      Radius.circular(borderRadius),
    );

    final path = Path()..addRRect(rrect);
    final metrics = path.computeMetrics();

    for (final metric in metrics) {
      double distance = 0.0;
      while (distance < metric.length) {
        final next = distance + dashLength;
        final extract = metric.extractPath(
          distance,
          next > metric.length ? metric.length : next,
        );
        canvas.drawPath(extract, paint);
        distance = next + dashGap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

