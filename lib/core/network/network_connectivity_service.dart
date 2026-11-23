import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkConnectivityService {
  Future<bool> isConnected();
  Stream<bool> get onConnectivityChanged;
}

class DefaultNetworkConnectivityService implements NetworkConnectivityService {
  final Connectivity _connectivity;

  DefaultNetworkConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  static NetworkConnectivityService? testInstance;

  @override
  Future<bool> isConnected() async {
    if (testInstance != null) {
      return testInstance!.isConnected();
    }
    try {
      final results = await _connectivity.checkConnectivity();
      return hasConnection(results);
    } catch (_) {
      // In test environments without platform channel implementation, default to online
      return true;
    }
  }

  @override
  Stream<bool> get onConnectivityChanged {
    if (testInstance != null) {
      return testInstance!.onConnectivityChanged;
    }
    try {
      return _connectivity.onConnectivityChanged.map(hasConnection);
    } catch (_) {
      return const Stream.empty();
    }
  }

  static bool hasConnection(List<ConnectivityResult> results) {
    if (results.isEmpty) return false;
    return results.any((r) => r != ConnectivityResult.none);
  }
}

