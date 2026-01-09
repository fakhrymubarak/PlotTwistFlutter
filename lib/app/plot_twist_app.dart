import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../core/network/network_inspector.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/auth/presentation/bloc/auth_event.dart';
import '../features/auth/presentation/bloc/auth_state.dart';
import '../features/auth/presentation/pages/auth_gate_screen.dart';
import 'home_shell.dart';

class PlotTwistApp extends StatefulWidget {
  const PlotTwistApp({super.key});

  @override
  State<PlotTwistApp> createState() => _PlotTwistAppState();
}

class _PlotTwistAppState extends State<PlotTwistApp> {
  late final AuthBloc _authBloc;
  late final AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();
    _authBloc = AuthBloc(authRepository: Get.find<AuthRepository>())
      ..add(const CheckAuthRequested());
    _appLinks = AppLinks();
    _initDeepLinks();
  }

  void _initDeepLinks() {
    // Handle deep links when app is already running
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      _handleDeepLink(uri);
    });

    // Handle deep link that opened the app
    _appLinks.getInitialLink().then((uri) {
      if (uri != null) {
        _handleDeepLink(uri);
      }
    });
  }

  void _handleDeepLink(Uri uri) {
    // In plottwist://auth/callback, 'auth' is the HOST, '/callback' is the path
    if (uri.scheme == 'plottwist' && uri.host == 'auth') {
      final approved = uri.queryParameters['approved'];
      if (approved != null) {
        final normalized = approved.toLowerCase();
        final isApproved =
            normalized == 'true' || normalized == '1' || normalized == 'yes';
        if (!isApproved) {
          _authBloc.add(const AuthApprovalDenied());
          return;
        }
      }

      // Extract request_token from query parameters
      final requestToken = uri.queryParameters['request_token'];
      if (requestToken != null && requestToken.isNotEmpty) {
        // Directly complete auth with the token from the URL
        _authBloc.add(AuthCompletionRequested(requestToken));
      } else {
        // Fallback: try to use pending token
        _authBloc.add(const DeepLinkReceived());
      }
    }
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    _authBloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final networkInspector = Get.find<NetworkInspector>();
    return BlocProvider.value(
      value: _authBloc,
      child: MaterialApp(
        title: 'PlotTwist',
        navigatorKey: networkInspector.navigatorKey,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B3A57)),
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFFF2F2F2),
        ),
        home: BlocBuilder<AuthBloc, AuthState>(
          builder: (context, state) {
            if (state is Authenticated) {
              return const HomeShell();
            }
            return const AuthGateScreen();
          },
        ),
      ),
    );
  }
}
