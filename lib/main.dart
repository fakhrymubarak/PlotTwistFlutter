import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';

import 'app/plot_twist_app.dart';
import 'core/config/tmdb_config.dart';
import 'core/db/app_database.dart';
import 'core/network/dio_client.dart';
import 'core/network/network_inspector.dart';
import 'core/notifications/inspector_notification_service.dart';
import 'features/discovery/data/datasources/movie_local_data_source_impl.dart';
import 'features/discovery/data/datasources/movie_remote_data_source_impl.dart';
import 'features/discovery/data/repositories/movie_repository_impl.dart';
import 'features/discovery/domain/repositories/movie_repository.dart';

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
  final dio = DioClient().instance;
  networkInspector.attachToDio(dio);
  final database = AppDatabase();
  final remoteDataSource = MovieRemoteDataSourceImpl(dio);
  final localDataSource = MovieLocalDataSourceImpl(database);
  final repository = MovieRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
  );

  Get.put<MovieRepository>(repository, permanent: true);
  Get.put<NetworkInspector>(networkInspector, permanent: true);

  runApp(const PlotTwistApp());
}
