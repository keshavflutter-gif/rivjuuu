import 'package:equatable/equatable.dart';

class NetworkState extends Equatable {
  final bool isConnected;
  final bool isChecking;

  const NetworkState({
    this.isConnected = true,
    this.isChecking = false,
  });

  NetworkState copyWith({
    bool? isConnected,
    bool? isChecking,
  }) {
    return NetworkState(
      isConnected: isConnected ?? this.isConnected,
      isChecking: isChecking ?? this.isChecking,
    );
  }

  @override
  List<Object?> get props => [isConnected, isChecking];
}

