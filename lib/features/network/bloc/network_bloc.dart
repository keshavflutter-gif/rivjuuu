import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/network/network_connectivity_service.dart';
import 'network_event.dart';
import 'network_state.dart';

class NetworkBloc extends Bloc<NetworkEvent, NetworkState> {
  final NetworkConnectivityService _connectivityService;
  StreamSubscription<bool>? _connectivitySubscription;

  NetworkBloc({NetworkConnectivityService? connectivityService})
      : _connectivityService =
            connectivityService ?? DefaultNetworkConnectivityService(),
        super(const NetworkState(isConnected: true, isChecking: false)) {
    on<NetworkCheckRequested>(_onNetworkCheckRequested);
    on<NetworkStatusChanged>(_onNetworkStatusChanged);

    _connectivitySubscription =
        _connectivityService.onConnectivityChanged.listen((isConnected) {
      add(NetworkStatusChanged(isConnected));
    });
  }

  Future<void> _onNetworkCheckRequested(
    NetworkCheckRequested event,
    Emitter<NetworkState> emit,
  ) async {
    emit(state.copyWith(isChecking: true));
    final connected = await _connectivityService.isConnected();
    emit(state.copyWith(
      isConnected: connected,
      isChecking: false,
    ));
  }

  void _onNetworkStatusChanged(
    NetworkStatusChanged event,
    Emitter<NetworkState> emit,
  ) {
    emit(state.copyWith(
      isConnected: event.isConnected,
      isChecking: false,
    ));
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }
}

