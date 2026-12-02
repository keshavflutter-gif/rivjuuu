import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

enum LocationPermissionIssue {
  gpsDisabled,
  denied,
  permanentlyDenied,
}

class GpsPositionResult {
  final double? latitude;
  final double? longitude;
  final LocationPermissionIssue? issue;
  final String? errorMessage;

  const GpsPositionResult({
    this.latitude,
    this.longitude,
    this.issue,
    this.errorMessage,
  });

  bool get hasCoordinates => latitude != null && longitude != null;
}

class ReverseGeocodedAddress {
  final String? address;
  final String? city;
  final String? postalCode;
  final String? countryCode;
  final String? fullAddress;

  const ReverseGeocodedAddress({
    this.address,
    this.city,
    this.postalCode,
    this.countryCode,
    this.fullAddress,
  });
}

class CoordinatesResult {
  final double latitude;
  final double longitude;

  const CoordinatesResult({
    required this.latitude,
    required this.longitude,
  });
}

abstract class LocationPickerService {
  Future<GpsPositionResult> getCurrentGpsPosition();
  Future<ReverseGeocodedAddress?> reverseGeocode(
    double latitude,
    double longitude,
  );
  Future<CoordinatesResult?> searchLocation(String query);
  Future<bool> openAppSettings();
  Future<bool> openLocationSettings();
}

class DeviceLocationPickerService implements LocationPickerService {
  final Geocoding _geocoding;

  DeviceLocationPickerService({Geocoding? geocoding})
      : _geocoding = geocoding ?? Geocoding();

  @override
  Future<GpsPositionResult> getCurrentGpsPosition() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return const GpsPositionResult(
          issue: LocationPermissionIssue.gpsDisabled,
          errorMessage:
              'GPS is turned off. Please enable location services or select your location manually on the map.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          return const GpsPositionResult(
            issue: LocationPermissionIssue.denied,
            errorMessage:
                'Location permission was denied. You can still select your restaurant location manually on the map.',
          );
        }
      }

      if (permission == LocationPermission.deniedForever) {
        return const GpsPositionResult(
          issue: LocationPermissionIssue.permanentlyDenied,
          errorMessage:
              'Location permission is permanently denied. Enable it in Settings or select your location manually on the map.',
        );
      }

      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            timeLimit: Duration(seconds: 12),
          ),
        );
      } catch (_) {
        position = await Geolocator.getLastKnownPosition();
      }

      if (position == null) {
        return const GpsPositionResult(
          errorMessage:
              'Unable to get current GPS location. Please select your location manually on the map.',
        );
      }

      return GpsPositionResult(
        latitude: position.latitude,
        longitude: position.longitude,
      );
    } catch (e) {
      return GpsPositionResult(
        errorMessage:
            'Could not retrieve GPS location. Please select your location manually on the map.',
      );
    }
  }

  @override
  Future<ReverseGeocodedAddress?> reverseGeocode(
    double latitude,
    double longitude,
  ) async {
    try {
      final placemarks =
          await _geocoding.placemarkFromCoordinates(latitude, longitude);
      if (placemarks.isEmpty) return null;

      final p = placemarks.first;
      final streetParts = <String>[
        if (p.street != null && p.street!.trim().isNotEmpty) p.street!.trim(),
        if (p.subLocality != null &&
            p.subLocality!.trim().isNotEmpty &&
            p.subLocality!.trim() != p.street?.trim())
          p.subLocality!.trim(),
      ];

      final city = (p.locality != null && p.locality!.trim().isNotEmpty)
          ? p.locality!.trim()
          : (p.subAdministrativeArea != null &&
                  p.subAdministrativeArea!.trim().isNotEmpty)
              ? p.subAdministrativeArea!.trim()
              : null;

      final postalCode =
          (p.postalCode != null && p.postalCode!.trim().isNotEmpty)
              ? p.postalCode!.trim()
              : null;

      final countryCode =
          (p.isoCountryCode != null && p.isoCountryCode!.trim().isNotEmpty)
              ? p.isoCountryCode!.trim().toUpperCase()
              : null;

      final streetAddress = streetParts.join(', ');
      final fullParts = <String>[
        if (streetAddress.isNotEmpty) streetAddress,
        ?city,
        ?postalCode,
        if (p.country != null && p.country!.trim().isNotEmpty)
          p.country!.trim(),
      ];

      final fullAddress = fullParts.join(', ');
      if (streetAddress.isEmpty && fullAddress.isEmpty) {
        return null;
      }

      return ReverseGeocodedAddress(
        address: streetAddress.isNotEmpty ? streetAddress : fullAddress,
        city: city,
        postalCode: postalCode,
        countryCode: countryCode,
        fullAddress: fullAddress.isNotEmpty ? fullAddress : streetAddress,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<CoordinatesResult?> searchLocation(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return null;
    try {
      final locations = await _geocoding.locationFromAddress(trimmed);
      if (locations.isEmpty) return null;
      final first = locations.first;
      return CoordinatesResult(
        latitude: first.latitude,
        longitude: first.longitude,
      );
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}

