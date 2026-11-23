import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/network_bloc.dart';
import '../bloc/network_event.dart';
import '../bloc/network_state.dart';
import '../view/no_internet_page.dart';

class NetworkAwareWrapper extends StatelessWidget {
  final Widget child;

  const NetworkAwareWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    try {
      return BlocBuilder<NetworkBloc, NetworkState>(
        buildWhen: (prev, curr) =>
            prev.isConnected != curr.isConnected ||
            prev.isChecking != curr.isChecking,
        builder: (context, state) {
          return Stack(
            children: [
              child,
              if (!state.isConnected)
                Positioned.fill(
                  child: NoInternetPage(
                    isChecking: state.isChecking,
                    onRetry: () {
                      context
                          .read<NetworkBloc>()
                          .add(const NetworkCheckRequested());
                    },
                  ),
                ),
            ],
          );
        },
      );
    } catch (_) {
      return child;
    }
  }
}
