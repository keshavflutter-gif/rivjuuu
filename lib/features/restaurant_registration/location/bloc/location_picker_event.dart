import 'package:equatable/equatable.dart';

abstract class LocationPickerEvent extends Equatable {
  const LocationPickerEvent();

  @override
  List<Object?> get props => [];
}

class LocationPickerInitialized extends LocationPickerEvent {
  final double? initialLatitude;
  final double? initialLongitude;

  const LocationPickerInitialized({
    this.initialLatitude,
    this.initialLongitude,
  });

  @override
  List<Object?> get props => [initialLatitude, initialLongitude];
}

class CurrentLocationRequested extends LocationPickerEvent {
  const CurrentLocationRequested();
}

class MapLocationSelected extends LocationPickerEvent {
  final double latitude;
  final double longitude;
  final bool animateCamera;

  const MapLocationSelected({
    required this.latitude,
    required this.longitude,
    this.animateCamera = false,
  });

  @override
  List<Object?> get props => [latitude, longitude, animateCamera];
}

class LocationSearchSubmitted extends LocationPickerEvent {
  final String query;

  const LocationSearchSubmitted(this.query);

  @override
  List<Object?> get props => [query];
}

class LocationBannerDismissed extends LocationPickerEvent {
  const LocationBannerDismissed();
}

