import 'package:equatable/equatable.dart';
import '../models/user_profile_model.dart';

class ProfileState extends Equatable {
  final UserProfileModel profile;
  final bool isSavedSuccess;
  final bool isLoading;
  final bool isSaving;
  final String? successMessage;
  final String? error;

  const ProfileState({
    required this.profile,
    this.isSavedSuccess = false,
    this.isLoading = false,
    this.isSaving = false,
    this.successMessage,
    this.error,
  });

  static const defaultProfile = UserProfileModel(
    name: 'Márk Szilágyi',
    email: 'mark.szilagyi@example.com',
    initials: 'MS',
    reviewCount: 6,
    favoriteRestaurantCount: 5,
    favoriteCouponCount: 3,
    friendsCount: 32,
    friendRequestsCount: 2,
  );

  ProfileState copyWith({
    UserProfileModel? profile,
    bool? isSavedSuccess,
    bool? isLoading,
    bool? isSaving,
    String? successMessage,
    String? error,
  }) {
    return ProfileState(
      profile: profile ?? this.profile,
      isSavedSuccess: isSavedSuccess ?? this.isSavedSuccess,
      isLoading: isLoading ?? this.isLoading,
      isSaving: isSaving ?? this.isSaving,
      successMessage: successMessage ?? this.successMessage,
      error: error,
    );
  }

  @override
  List<Object?> get props =>
      [profile, isSavedSuccess, isLoading, isSaving, successMessage, error];
}
