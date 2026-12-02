import 'package:equatable/equatable.dart';
import '../service/location_picker_service.dart';

class LocationPickerState extends Equatable {
  final double? selectedLatitude;
  final double? selectedLongitude;
  final String? address;
  final String? city;
  final String? postalCode;
  final String? countryCode;
  final String? fullAddress;
  final bool isLoadingLocation;
  final bool isReverseGeocoding;
  final bool isSearching;
  final LocationPermissionIssue? permissionIssue;
  final String? statusMessage;
  final int cameraUpdateSeq;

  const LocationPickerState({
    this.selectedLatitude,
    this.selectedLongitude,
    this.address,
    this.city,
    this.postalCode,
    this.countryCode,
    this.fullAddress,
    this.isLoadingLocation = false,
    this.isReverseGeocoding = false,
    this.isSearching = false,
    this.permissionIssue,
    this.statusMessage,
    this.cameraUpdateSeq = 0,
  });

  bool get hasValidSelection =>
      selectedLatitude != null &&
      selectedLongitude != null &&
      selectedLatitude! >= -90 &&
      selectedLatitude! <= 90 &&
      selectedLongitude! >= -180 &&
      selectedLongitude! <= 180;

  LocationPickerState copyWith({
    double? selectedLatitude,
    double? selectedLongitude,
    String? address,
    String? city,
    String? postalCode,
    String? countryCode,
    String? fullAddress,
    bool clearAddressFields = false,
    bool? isLoadingLocation,
    bool? isReverseGeocoding,
    bool? isSearching,
    LocationPermissionIssue? permissionIssue,
    bool clearPermissionIssue = false,
    String? statusMessage,
    bool clearStatusMessage = false,
    int? cameraUpdateSeq,
  }) {
    return LocationPickerState(
      selectedLatitude: selectedLatitude ?? this.selectedLatitude,
      selectedLongitude: selectedLongitude ?? this.selectedLongitude,
      address: clearAddressFields ? null : (address ?? this.address),
      city: clearAddressFields ? null : (city ?? this.city),
      postalCode: clearAddressFields ? null : (postalCode ?? this.postalCode),
      countryCode:
          clearAddressFields ? null : (countryCode ?? this.countryCode),
      fullAddress:
          clearAddressFields ? null : (fullAddress ?? this.fullAddress),
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      isReverseGeocoding: isReverseGeocoding ?? this.isReverseGeocoding,
      isSearching: isSearching ?? this.isSearching,
      permissionIssue: clearPermissionIssue
          ? null
          : (permissionIssue ?? this.permissionIssue),
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
      cameraUpdateSeq: cameraUpdateSeq ?? this.cameraUpdateSeq,
    );
  }

  @override
  List<Object?> get props => [
        selectedLatitude,
        selectedLongitude,
        address,
        city,
        postalCode,
        countryCode,
        fullAddress,
        isLoadingLocation,
        isReverseGeocoding,
        isSearching,
        permissionIssue,
        statusMessage,
        cameraUpdateSeq,
      ];
}

