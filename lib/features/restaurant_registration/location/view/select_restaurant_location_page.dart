import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../core/constants/app_colors.dart';
import '../bloc/location_picker_bloc.dart';
import '../bloc/location_picker_event.dart';
import '../bloc/location_picker_state.dart';
import '../models/picked_location_model.dart';
import '../service/location_picker_service.dart';

class SelectRestaurantLocationPage extends StatelessWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final LocationPickerService? locationPickerService;

  const SelectRestaurantLocationPage({
    super.key,
    this.initialLatitude,
    this.initialLongitude,
    this.locationPickerService,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LocationPickerBloc(service: locationPickerService)
        ..add(LocationPickerInitialized(
          initialLatitude: initialLatitude,
          initialLongitude: initialLongitude,
        )),
      child: _SelectRestaurantLocationView(
        initialLatitude: initialLatitude,
        initialLongitude: initialLongitude,
        locationPickerService:
            locationPickerService ?? DeviceLocationPickerService(),
      ),
    );
  }
}

class _SelectRestaurantLocationView extends StatefulWidget {
  final double? initialLatitude;
  final double? initialLongitude;
  final LocationPickerService locationPickerService;

  const _SelectRestaurantLocationView({
    this.initialLatitude,
    this.initialLongitude,
    required this.locationPickerService,
  });

  @override
  State<_SelectRestaurantLocationView> createState() =>
      _SelectRestaurantLocationViewState();
}

class _SelectRestaurantLocationViewState
    extends State<_SelectRestaurantLocationView> {
  final Completer<GoogleMapController> _mapController = Completer();
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _animateCameraTo(double lat, double lng) async {
    if (!_mapController.isCompleted) return;
    try {
      final controller = await _mapController.future;
      await controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: LatLng(lat, lng), zoom: 16),
        ),
      );
    } catch (_) {}
  }

  void _onSearch() {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    context.read<LocationPickerBloc>().add(LocationSearchSubmitted(query));
  }

  void _onConfirm(LocationPickerState state) {
    if (!state.hasValidSelection) return;
    Navigator.of(context).pop(
      PickedLocation(
        latitude: state.selectedLatitude!,
        longitude: state.selectedLongitude!,
        address: state.address,
        city: state.city,
        postalCode: state.postalCode,
        countryCode: state.countryCode,
        fullAddress: state.fullAddress,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasInitial =
        widget.initialLatitude != null && widget.initialLongitude != null;
    final initialTarget = hasInitial
        ? LatLng(widget.initialLatitude!, widget.initialLongitude!)
        : const LatLng(0, 0);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: SafeArea(
          bottom: false,
        child: BlocConsumer<LocationPickerBloc, LocationPickerState>(
          listenWhen: (prev, curr) =>
              prev.cameraUpdateSeq != curr.cameraUpdateSeq &&
              curr.hasValidSelection,
          listener: (context, state) {
            _animateCameraTo(state.selectedLatitude!, state.selectedLongitude!);
          },
          builder: (context, state) {
            final bloc = context.read<LocationPickerBloc>();
            final markers = <Marker>{
              if (state.hasValidSelection)
                Marker(
                  markerId: const MarkerId('selected_restaurant_location'),
                  position: LatLng(
                    state.selectedLatitude!,
                    state.selectedLongitude!,
                  ),
                  draggable: true,
                  onDragEnd: (newPos) {
                    bloc.add(MapLocationSelected(
                      latitude: newPos.latitude,
                      longitude: newPos.longitude,
                    ));
                  },
                ),
            };

            return Column(
              children: [
                // Top Header + Search Bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => Navigator.of(context).pop(),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.line),
                              ),
                              child: const Icon(
                                Icons.arrow_back_rounded,
                                size: 20,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Select restaurant location',
                              style: GoogleFonts.poppins(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Search field
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.line),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(width: 12),
                            const Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: AppColors.muted,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _searchController,
                                textInputAction: TextInputAction.search,
                                onSubmitted: (_) => _onSearch(),
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  color: AppColors.navy,
                                ),
                                decoration: InputDecoration(
                                  filled: false,
                                  hintText: 'Search address, street or city...',
                                  hintStyle: GoogleFonts.poppins(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                  ),
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  disabledBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  focusedErrorBorder: InputBorder.none,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                              ),
                            ),
                            if (state.isSearching)
                              const Padding(
                                padding: EdgeInsets.only(right: 12),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.coral,
                                  ),
                                ),
                              )
                            else
                              IconButton(
                                onPressed: _onSearch,
                                icon: const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 20,
                                  color: AppColors.coral,
                                ),
                                tooltip: 'Search location',
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Map Area
                Expanded(
                  child: Stack(
                    children: [
                      GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: initialTarget,
                          zoom: hasInitial ? 16 : 2,
                        ),
                        onMapCreated: (controller) {
                          if (!_mapController.isCompleted) {
                            _mapController.complete(controller);
                          }
                        },
                        onTap: (latLng) {
                          bloc.add(MapLocationSelected(
                            latitude: latLng.latitude,
                            longitude: latLng.longitude,
                          ));
                        },
                        markers: markers,
                        myLocationEnabled: state.permissionIssue == null,
                        myLocationButtonEnabled: false,
                        zoomControlsEnabled: false,
                        mapToolbarEnabled: false,
                      ),

                      // Non-blocking warning / status banner
                      if (state.statusMessage != null)
                        Positioned(
                          top: 12,
                          left: 12,
                          right: 12,
                          child: Material(
                            elevation: 3,
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline_rounded,
                                    color: AppColors.coral,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      state.statusMessage!,
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppColors.navy,
                                      ),
                                    ),
                                  ),
                                  if (state.permissionIssue ==
                                          LocationPermissionIssue
                                              .permanentlyDenied ||
                                      state.permissionIssue ==
                                          LocationPermissionIssue.gpsDisabled)
                                    TextButton(
                                      onPressed: () {
                                        if (state.permissionIssue ==
                                            LocationPermissionIssue
                                                .gpsDisabled) {
                                          widget.locationPickerService
                                              .openLocationSettings();
                                        } else {
                                          widget.locationPickerService
                                              .openAppSettings();
                                        }
                                      },
                                      child: Text(
                                        'Settings',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.coral,
                                        ),
                                      ),
                                    ),
                                  GestureDetector(
                                    onTap: () => bloc.add(
                                      const LocationBannerDismissed(),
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
                        ),

                      // Current Location Floating Button
                      Positioned(
                        right: 16,
                        bottom: 16,
                        child: Material(
                          color: Colors.white,
                          elevation: 4,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: state.isLoadingLocation
                                ? null
                                : () => bloc.add(
                                      const CurrentLocationRequested(),
                                    ),
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Center(
                                child: state.isLoadingLocation
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: AppColors.coral,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.my_location_rounded,
                                        color: AppColors.coral,
                                        size: 22,
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom Details & Confirm Location Card
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(
                    20,
                    16,
                    20,
                    MediaQuery.of(context).padding.bottom + 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.08),
                        blurRadius: 16,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            color: AppColors.coral,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: state.isReverseGeocoding
                                ? Row(
                                    children: [
                                      const SizedBox(
                                        width: 14,
                                        height: 14,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.coral,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Fetching address...',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          color: AppColors.muted,
                                        ),
                                      ),
                                    ],
                                  )
                                : Text(
                                    state.hasValidSelection
                                        ? (state.fullAddress ??
                                            state.address ??
                                            'Address unavailable (you can enter it manually)')
                                        : 'Tap on the map or drag marker to select location',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.navy,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                          ),
                        ],
                      ),
                      if (state.hasValidSelection) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _CoordChip(
                                label: 'Latitude',
                                value: state.selectedLatitude!
                                    .toStringAsFixed(6),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CoordChip(
                                label: 'Longitude',
                                value: state.selectedLongitude!
                                    .toStringAsFixed(6),
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: state.hasValidSelection
                              ? () => _onConfirm(state)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.coral,
                            disabledBackgroundColor:
                                AppColors.coral.withValues(alpha: 0.4),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            'Confirm Location',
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
              ],
            );
          },
        ),
      ),
      ),
    );
  }
}

class _CoordChip extends StatelessWidget {
  final String label;
  final String value;

  const _CoordChip({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.cream,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 10.5,
              color: AppColors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12.5,
              color: AppColors.navy,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

