import 'dart:async';
import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

class ProfileLoaded extends ProfileEvent {
  const ProfileLoaded();
}

class ProfileRefreshed extends ProfileEvent {
  final Completer<void>? completer;

  const ProfileRefreshed({this.completer});

  @override
  List<Object?> get props => [completer];
}

class ProfileNameUpdated extends ProfileEvent {
  final String newName;
  final String? avatarUrl;
  final Completer<String>? completer;

  const ProfileNameUpdated(
    this.newName, {
    this.avatarUrl,
    this.completer,
  });

  @override
  List<Object?> get props => [newName, avatarUrl, completer];
}
