import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/customer/customer_profile_repository.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import 'profile_view.dart';

class ProfilePage extends StatelessWidget {
  final ProfileBloc? profileBloc;
  final CustomerProfileRepository? customerProfileRepository;

  const ProfilePage({
    super.key,
    this.profileBloc,
    this.customerProfileRepository,
  });

  @override
  Widget build(BuildContext context) {
    if (profileBloc != null) {
      return BlocProvider.value(
        value: profileBloc!,
        child: const ProfileView(),
      );
    }
    return BlocProvider(
      create: (_) => ProfileBloc(
        customerProfileRepository: customerProfileRepository,
      )..add(const ProfileLoaded()),
      child: const ProfileView(),
    );
  }
}
