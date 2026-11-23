import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rivjuuu/core/constants/app_assets.dart';
import 'package:rivjuuu/core/network/network_connectivity_service.dart';
import 'package:rivjuuu/features/network/bloc/network_bloc.dart';
import 'package:rivjuuu/features/network/bloc/network_event.dart';
import 'package:rivjuuu/features/network/view/no_internet_page.dart';
import 'package:rivjuuu/features/network/widgets/network_aware_wrapper.dart';
import 'package:rivjuuu/l10n/app_localizations.dart';

class MockNetworkConnectivityService implements NetworkConnectivityService {
  bool connected;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();

  MockNetworkConnectivityService({this.connected = true});

  @override
  Future<bool> isConnected() async => connected;

  @override
  Stream<bool> get onConnectivityChanged => _controller.stream;

  void emitConnectivity(bool isConnected) {
    connected = isConnected;
    _controller.add(isConnected);
  }

  void dispose() {
    _controller.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('NetworkConnectivityService Connection Helper Tests', () {
    test('evaluates connectivity results correctly', () {
      expect(DefaultNetworkConnectivityService.hasConnection([ConnectivityResult.wifi]), isTrue);
      expect(DefaultNetworkConnectivityService.hasConnection([ConnectivityResult.mobile]), isTrue);
      expect(DefaultNetworkConnectivityService.hasConnection([ConnectivityResult.ethernet]), isTrue);
      expect(DefaultNetworkConnectivityService.hasConnection([ConnectivityResult.vpn]), isTrue);
      expect(DefaultNetworkConnectivityService.hasConnection([ConnectivityResult.none]), isFalse);
      expect(DefaultNetworkConnectivityService.hasConnection([]), isFalse);
    });
  });

  group('NetworkBloc State Management Tests', () {
    test('initializes with isConnected: true and updates when connectivity changes', () async {
      final mockService = MockNetworkConnectivityService(connected: true);
      final bloc = NetworkBloc(connectivityService: mockService);

      expect(bloc.state.isConnected, isTrue);
      expect(bloc.state.isChecking, isFalse);

      mockService.emitConnectivity(false);
      await Future.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.isConnected, isFalse);

      mockService.emitConnectivity(true);
      await Future.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.isConnected, isTrue);

      await bloc.close();
      mockService.dispose();
    });

    test('NetworkCheckRequested checks service and updates state', () async {
      final mockService = MockNetworkConnectivityService(connected: false);
      final bloc = NetworkBloc(connectivityService: mockService);

      bloc.add(const NetworkCheckRequested());
      await Future.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.isConnected, isFalse);

      mockService.connected = true;
      bloc.add(const NetworkCheckRequested());
      await Future.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.isConnected, isTrue);

      await bloc.close();
      mockService.dispose();
    });
  });

  group('NoInternetPage UI Tests', () {
    testWidgets('renders App Logo, offline icon, title, description, and Try Again button', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      bool retryCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: NoInternetPage(
            onRetry: () {
              retryCalled = true;
            },
          ),
        ),
      );

      await tester.pumpAndSettle();

      // 1. Verify App Logo
      final logoFinder = find.byWidgetPredicate(
        (widget) => widget is Image && widget.image is AssetImage && (widget.image as AssetImage).assetName == AppAssets.logo,
      );
      expect(logoFinder, findsOneWidget);

      // 2. Verify Wifi Off icon
      expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

      // 3. Verify Title and Subtitle
      expect(find.text('No Internet Connection'), findsOneWidget);
      expect(find.text('Please check your network settings and try again.'), findsOneWidget);

      // 4. Verify Try Again Button
      expect(find.text('Try again'), findsOneWidget);

      // 5. Tap Try Again
      await tester.tap(find.text('Try again'));
      await tester.pump();

      expect(retryCalled, isTrue);
      await tester.pump(const Duration(milliseconds: 700));
    });

    testWidgets('renders Hungarian localized text on NoInternetPage', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale('hu'),
          home: NoInternetPage(),
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Nincs internetkapcsolat'), findsOneWidget);
      expect(find.text('Kérjük, ellenőrizd a hálózati beállításokat és próbáld újra.'), findsOneWidget);
      expect(find.text('Próbáld újra'), findsOneWidget);
    });
  });

  group('NetworkAwareWrapper Integration Tests', () {
    testWidgets('shows child when online, shows NoInternetPage when offline, hides it when back online', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final mockService = MockNetworkConnectivityService(connected: true);
      final bloc = NetworkBloc(connectivityService: mockService);
      addTearDown(() async {
        mockService.dispose();
        await bloc.close();
      });

      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: BlocProvider<NetworkBloc>.value(
            value: bloc,
            child: const NetworkAwareWrapper(
              child: Scaffold(
                body: Center(
                  child: Text('Main Screen Content'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pumpAndSettle();

      // Online: Main screen content is visible, NoInternetPage is NOT visible
      expect(find.text('Main Screen Content'), findsOneWidget);
      expect(find.byType(NoInternetPage), findsNothing);

      // Transition to Offline
      mockService.emitConnectivity(false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Offline: NoInternetPage is displayed over child
      expect(find.byType(NoInternetPage), findsOneWidget);
      expect(find.text('No Internet Connection'), findsOneWidget);

      // Transition back to Online
      mockService.emitConnectivity(true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Online again: NoInternetPage is dismissed, Main Screen is visible
      expect(find.byType(NoInternetPage), findsNothing);
      expect(find.text('Main Screen Content'), findsOneWidget);
    });
  });
}
