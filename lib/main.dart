import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app/plot_twist_app.dart';
import 'core/config/tmdb_config.dart';
import 'core/di/core_di.dart';
import 'core/network/network_inspector.dart';
import 'core/notifications/inspector_notification_service.dart';
import 'features/discovery/di/discovery_di.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final networkInspector = TmdbConfig.enableAliceInspector
      ? NetworkInspector.enabled()
      : NetworkInspector.disabled();
  final inspectorNotificationService = InspectorNotificationService();
  await inspectorNotificationService.initialize(
    inspector: networkInspector,
  );
  registerCoreDependencies(networkInspector: networkInspector);
  registerDiscoveryDependencies(networkInspector: networkInspector);

  runApp(const PlotTwistApp());
}
