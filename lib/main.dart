import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'app/plot_twist_app.dart';
import 'core/config/tmdb_config.dart';
import 'core/di/core_di.dart';
import 'core/network/dio_client.dart';
import 'core/network/network_inspector.dart';
import 'core/notifications/inspector_notification_service.dart';
import 'features/auth/di/auth_di.dart';
import 'features/discovery/di/discovery_di.dart';
import 'features/profile/di/profile_di.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: '.env');

  final networkInspector = TmdbConfig.enableAliceInspector
      ? NetworkInspector.enabled()
      : NetworkInspector.disabled();
  final inspectorNotificationService = InspectorNotificationService();
  await inspectorNotificationService.initialize(inspector: networkInspector);

  // Create Dio client once and share
  final dio = DioClient().instance;
  networkInspector.attachToDio(dio);

  registerCoreDependencies(networkInspector: networkInspector);
  registerAuthDependencies(dio: dio);
  registerDiscoveryDependencies(networkInspector: networkInspector, dio: dio);
  registerProfileDependencies(dio: dio);

  runApp(const PlotTwistApp());
}
