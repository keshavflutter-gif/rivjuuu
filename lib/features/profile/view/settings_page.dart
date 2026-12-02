import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/customer/customer_settings_repository.dart';
import '../../auth/logout/bloc/logout_bloc.dart';
import 'settings_view.dart';

class SettingsPage extends StatelessWidget {
  final LogoutBloc? logoutBloc;
  final CustomerSettingsRepository? customerSettingsRepository;

  const SettingsPage({
    super.key,
    this.logoutBloc,
    this.customerSettingsRepository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => logoutBloc ?? LogoutBloc(),
      child: SettingsView(
        customerSettingsRepository: customerSettingsRepository,
      ),
    );
  }
}
