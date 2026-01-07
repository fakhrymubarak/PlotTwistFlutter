import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../network/network_inspector.dart';

class InspectorNotificationService {
  InspectorNotificationService({
    FlutterLocalNotificationsPlugin? plugin,
    SharedPreferences? preferences,
  })  : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
        _preferences = preferences;

  final FlutterLocalNotificationsPlugin _plugin;
  SharedPreferences? _preferences;

  static const int _notificationId = 1701;
  static const String _payload = 'open_network_inspector';
  static const String _channelId = 'network_inspector';
  static const String _channelName = 'Network Inspector';
  static const String _channelDescription =
      'Open the in-app network inspector.';
  static const String _permissionRequestedKey =
      'inspector_notification_permission_requested';

  Future<void> initialize({
    required NetworkInspector inspector,
  }) async {
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings();
    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (response) {
        if (response.payload == _payload) {
          inspector.showInspector();
        }
      },
    );

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true &&
        launchDetails?.notificationResponse?.payload == _payload) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        inspector.showInspector();
      });
    }

    if (inspector.isEnabled) {
      final preferences = await _getPreferences();
      final hasRequested =
          preferences.getBool(_permissionRequestedKey) ?? false;
      if (!hasRequested) {
        await _requestPermissions();
        await preferences.setBool(_permissionRequestedKey, true);
      }
      await _showPersistentNotification();
    } else {
      await _plugin.cancel(_notificationId);
    }
  }

  Future<SharedPreferences> _getPreferences() async {
    final cached = _preferences;
    if (cached != null) {
      return cached;
    }
    final instance = await SharedPreferences.getInstance();
    _preferences = instance;
    return instance;
  }

  Future<void> _requestPermissions() async {
    if (kIsWeb) {
      return;
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        await _plugin
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission();
        break;
      case TargetPlatform.iOS:
        await _plugin
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: false,
              sound: false,
            );
        break;
      case TargetPlatform.macOS:
        await _plugin
            .resolvePlatformSpecificImplementation<
                MacOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(
              alert: true,
              badge: false,
              sound: false,
            );
        break;
      default:
        break;
    }
  }

  Future<void> _showPersistentNotification() async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.low,
      priority: Priority.low,
      ongoing: true,
      autoCancel: false,
      playSound: false,
      enableVibration: false,
    );
    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentSound: false,
      presentBadge: false,
    );
    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _plugin.show(
      _notificationId,
      'Network inspector enabled',
      'Tap to open Alice',
      details,
      payload: _payload,
    );
  }
}
