import 'package:alice/alice.dart';
import 'package:alice_dio/alice_dio_adapter.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class NetworkInspector {
  NetworkInspector._({
    required bool enabled,
    required GlobalKey<NavigatorState> navigatorKey,
    Alice? alice,
    AliceDioAdapter? adapter,
  })  : _enabled = enabled,
        _navigatorKey = navigatorKey,
        _alice = alice,
        _adapter = adapter;

  factory NetworkInspector.enabled() {
    final navigatorKey = GlobalKey<NavigatorState>();
    final alice = Alice();
    alice.setNavigatorKey(navigatorKey);
    final adapter = AliceDioAdapter();
    alice.addAdapter(adapter);
    return NetworkInspector._(
      enabled: true,
      navigatorKey: navigatorKey,
      alice: alice,
      adapter: adapter,
    );
  }

  factory NetworkInspector.disabled() {
    return NetworkInspector._(
      enabled: false,
      navigatorKey: GlobalKey<NavigatorState>(),
    );
  }

  final bool _enabled;
  final GlobalKey<NavigatorState> _navigatorKey;
  final Alice? _alice;
  final AliceDioAdapter? _adapter;

  bool get isEnabled => _enabled;

  GlobalKey<NavigatorState> get navigatorKey => _navigatorKey;

  void attachToDio(Dio dio) {
    final adapter = _adapter;
    if (adapter != null) {
      dio.interceptors.add(adapter);
    }
  }

  void showInspector() {
    _alice?.showInspector();
  }
}
