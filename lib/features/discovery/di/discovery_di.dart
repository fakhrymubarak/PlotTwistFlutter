import 'package:get/get.dart';

import '../../../core/db/app_database.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/network_inspector.dart';
import '../data/datasources/movie_local_data_source_impl.dart';
import '../data/datasources/movie_remote_data_source_impl.dart';
import '../data/repositories/movie_repository_impl.dart';
import '../domain/repositories/movie_repository.dart';

void registerDiscoveryDependencies({
  required NetworkInspector networkInspector,
}) {
  if (Get.isRegistered<MovieRepository>()) {
    return;
  }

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
}
