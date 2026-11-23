import 'package:equatable/equatable.dart';

abstract class NetworkEvent extends Equatable {
  const NetworkEvent();

  @override
  List<Object?> get props => [];
}

class NetworkCheckRequested extends NetworkEvent {
  const NetworkCheckRequested();
}

class NetworkStatusChanged extends NetworkEvent {
  final bool isConnected;

  const NetworkStatusChanged(this.isConnected);

  @override
  List<Object?> get props => [isConnected];
}

