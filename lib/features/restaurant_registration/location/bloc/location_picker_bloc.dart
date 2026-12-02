import 'package:flutter_bloc/flutter_bloc.dart';
import '../service/location_picker_service.dart';
import 'location_picker_event.dart';
import 'location_picker_state.dart';

class LocationPickerBloc
    extends Bloc<LocationPickerEvent, LocationPickerState> {
  final LocationPickerService _service;

  LocationPickerBloc({LocationPickerService? service})
      : _service = service ?? DeviceLocationPickerService(),
        super(const LocationPickerState()) {
    on<LocationPickerInitialized>(_onInitialized);
    on<CurrentLocationRequested>(_onCurrentLocationRequested);
    on<MapLocationSelected>(_onMapLocationSelected);
    on<LocationSearchSubmitted>(_onLocationSearchSubmitted);
    on<LocationBannerDismissed>(_onBannerDismissed);
  }

  Future<void> _onInitialized(
    LocationPickerInitialized event,
    Emitter<LocationPickerState> emit,
  ) async {
    if (event.initialLatitude != null && event.initialLongitude != null) {
      await _selectAndGeocode(
        emit,
        latitude: event.initialLatitude!,
        longitude: event.initialLongitude!,
        animateCamera: true,
      );
      return;
    }
    await _fetchCurrentGps(emit);
  }

  Future<void> _onCurrentLocationRequested(
    CurrentLocationRequested event,
    Emitter<LocationPickerState> emit,
  ) async {
    await _fetchCurrentGps(emit);
  }

  Future<void> _fetchCurrentGps(Emitter<LocationPickerState> emit) async {
    emit(state.copyWith(
      isLoadingLocation: true,
      clearStatusMessage: true,
      clearPermissionIssue: true,
    ));

    final result = await _service.getCurrentGpsPosition();
    if (result.hasCoordinates) {
      await _selectAndGeocode(
        emit,
        latitude: result.latitude!,
        longitude: result.longitude!,
        animateCamera: true,
      );
      emit(state.copyWith(isLoadingLocation: false));
    } else {
      emit(state.copyWith(
        isLoadingLocation: false,
        permissionIssue: result.issue,
        statusMessage: result.errorMessage ??
            'Current location unavailable. Please tap on the map to select your restaurant location.',
      ));
    }
  }

  Future<void> _onMapLocationSelected(
    MapLocationSelected event,
    Emitter<LocationPickerState> emit,
  ) async {
    await _selectAndGeocode(
      emit,
      latitude: event.latitude,
      longitude: event.longitude,
      animateCamera: event.animateCamera,
    );
  }

  Future<void> _onLocationSearchSubmitted(
    LocationSearchSubmitted event,
    Emitter<LocationPickerState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) return;

    emit(state.copyWith(
      isSearching: true,
      clearStatusMessage: true,
    ));

    final coords = await _service.searchLocation(query);
    if (coords == null) {
      emit(state.copyWith(
        isSearching: false,
        statusMessage:
            'Could not find "$query". Try another address or tap directly on the map.',
      ));
      return;
    }

    emit(state.copyWith(isSearching: false));
    await _selectAndGeocode(
      emit,
      latitude: coords.latitude,
      longitude: coords.longitude,
      animateCamera: true,
    );
  }

  Future<void> _selectAndGeocode(
    Emitter<LocationPickerState> emit, {
    required double latitude,
    required double longitude,
    required bool animateCamera,
  }) async {
    emit(state.copyWith(
      selectedLatitude: latitude,
      selectedLongitude: longitude,
      clearAddressFields: true,
      isReverseGeocoding: true,
      clearStatusMessage: true,
      cameraUpdateSeq:
          animateCamera ? state.cameraUpdateSeq + 1 : state.cameraUpdateSeq,
    ));

    final geo = await _service.reverseGeocode(latitude, longitude);
    if (geo != null) {
      emit(state.copyWith(
        address: geo.address,
        city: geo.city,
        postalCode: geo.postalCode,
        countryCode: geo.countryCode,
        fullAddress: geo.fullAddress,
        isReverseGeocoding: false,
      ));
    } else {
      emit(state.copyWith(
        isReverseGeocoding: false,
      ));
    }
  }

  void _onBannerDismissed(
    LocationBannerDismissed event,
    Emitter<LocationPickerState> emit,
  ) {
    emit(state.copyWith(
      clearStatusMessage: true,
      clearPermissionIssue: true,
    ));
  }
}

