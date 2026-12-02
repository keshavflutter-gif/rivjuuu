import 'package:equatable/equatable.dart';

class PickedLocation extends Equatable {
  final double latitude;
  final double longitude;
  final String? address;
  final String? city;
  final String? postalCode;
  final String? countryCode;
  final String? fullAddress;

  const PickedLocation({
    required this.latitude,
    required this.longitude,
    this.address,
    this.city,
    this.postalCode,
    this.countryCode,
    this.fullAddress,
  });

  String get displayLabel {
    if (fullAddress != null && fullAddress!.trim().isNotEmpty) {
      return fullAddress!.trim();
    }
    if (address != null && address!.trim().isNotEmpty) {
      return address!.trim();
    }
    return '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
  }

  @override
  List<Object?> get props => [
        latitude,
        longitude,
        address,
        city,
        postalCode,
        countryCode,
        fullAddress,
      ];
}

