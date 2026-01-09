import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:plot_twist/core/network/network_inspector.dart';
import 'package:plot_twist/core/notifications/inspector_notification_service.dart';

class MockFlutterLocalNotificationsPlugin extends Mock
    implements FlutterLocalNotificationsPlugin {}

class MockAndroidNotificationsPlugin extends Mock
    implements AndroidFlutterLocalNotificationsPlugin {}

class TestNetworkInspector implements NetworkInspector {
  TestNetworkInspector(this._enabled);

  final bool _enabled;

  @override
  bool get isEnabled => _enabled;

  @override
  GlobalKey<NavigatorState> get navigatorKey => GlobalKey<NavigatorState>();

  @override
  void attachToDio(Dio dio) {}

  @override
  void showInspector() {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    registerFallbackValue(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
    );
    registerFallbackValue(
      const NotificationDetails(
        android: AndroidNotificationDetails('test_channel', 'Test'),
        iOS: DarwinNotificationDetails(),
      ),
    );
    registerFallbackValue((NotificationResponse response) {});
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('requests permission only once when enabled', () async {
    final plugin = MockFlutterLocalNotificationsPlugin();
    final androidPlugin = MockAndroidNotificationsPlugin();

    when(
      () => plugin.initialize(
        any(),
        onDidReceiveNotificationResponse: any(
          named: 'onDidReceiveNotificationResponse',
        ),
      ),
    ).thenAnswer((_) async => true);
    when(
      () => plugin.getNotificationAppLaunchDetails(),
    ).thenAnswer((_) async => null);
    when(
      () => plugin.show(
        any(),
        any(),
        any(),
        any(),
        payload: any(named: 'payload'),
      ),
    ).thenAnswer((_) async {});
    when(() => plugin.cancel(any())).thenAnswer((_) async {});
    when(
      () => plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >(),
    ).thenReturn(androidPlugin);
    when(
      () => androidPlugin.requestNotificationsPermission(),
    ).thenAnswer((_) async => true);

    final preferences = await SharedPreferences.getInstance();
    final service = InspectorNotificationService(
      plugin: plugin,
      preferences: preferences,
    );

    await service.initialize(inspector: TestNetworkInspector(true));
    await service.initialize(inspector: TestNetworkInspector(true));

    verify(() => androidPlugin.requestNotificationsPermission()).called(1);
    verify(
      () => plugin.show(
        any(),
        any(),
        any(),
        any(),
        payload: any(named: 'payload'),
      ),
    ).called(2);
    expect(
      preferences.getBool('inspector_notification_permission_requested'),
      isTrue,
    );
  });

  test('cancels notification when disabled', () async {
    final plugin = MockFlutterLocalNotificationsPlugin();

    when(
      () => plugin.initialize(
        any(),
        onDidReceiveNotificationResponse: any(
          named: 'onDidReceiveNotificationResponse',
        ),
      ),
    ).thenAnswer((_) async => true);
    when(
      () => plugin.getNotificationAppLaunchDetails(),
    ).thenAnswer((_) async => null);
    when(() => plugin.cancel(any())).thenAnswer((_) async {});

    final preferences = await SharedPreferences.getInstance();
    final service = InspectorNotificationService(
      plugin: plugin,
      preferences: preferences,
    );

    await service.initialize(inspector: TestNetworkInspector(false));

    verify(() => plugin.cancel(any())).called(1);
    verifyNever(
      () => plugin.show(
        any(),
        any(),
        any(),
        any(),
        payload: any(named: 'payload'),
      ),
    );
  });
}
