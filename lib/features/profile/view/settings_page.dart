import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/common/static_page_repository.dart';
import '../../../data/repositories/customer/customer_settings_repository.dart';
import '../../auth/logout/bloc/logout_bloc.dart';
import 'settings_view.dart';

class SettingsPage extends StatelessWidget {
  final LogoutBloc? logoutBloc;
  final CustomerSettingsRepository? customerSettingsRepository;
  final StaticPageRepository? staticPageRepository;

  const SettingsPage({
    super.key,
    this.logoutBloc,
    this.customerSettingsRepository,
    this.staticPageRepository,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => logoutBloc ?? LogoutBloc(),
      child: SettingsView(
        customerSettingsRepository: customerSettingsRepository,
        staticPageRepository: staticPageRepository,
      ),
    );
  }
}
