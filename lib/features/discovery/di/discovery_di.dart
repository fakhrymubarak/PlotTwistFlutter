import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../../core/db/app_database.dart';
import '../../../core/network/network_inspector.dart';
import '../../auth/domain/repositories/auth_repository.dart';
import '../data/datasources/movie_local_data_source_impl.dart';
import '../data/datasources/movie_remote_data_source_impl.dart';
import '../data/datasources/watchlist_local_data_source_impl.dart';
import '../data/datasources/watchlist_remote_data_source_impl.dart';
import '../data/repositories/movie_repository_impl.dart';
import '../domain/repositories/movie_repository.dart';

void registerDiscoveryDependencies({
  required NetworkInspector networkInspector,
  required Dio dio,
}) {
  if (Get.isRegistered<MovieRepository>()) {
    return;
  }

  final database = Get.find<AppDatabase>();
  final remoteDataSource = MovieRemoteDataSourceImpl(dio);
  final localDataSource = MovieLocalDataSourceImpl(database);
  final watchlistRemoteDataSource = WatchlistRemoteDataSourceImpl(dio);
  final watchlistLocalDataSource = WatchlistLocalDataSourceImpl(database);
  final repository = MovieRepositoryImpl(
    remoteDataSource: remoteDataSource,
    localDataSource: localDataSource,
    watchlistRemoteDataSource: watchlistRemoteDataSource,
    watchlistLocalDataSource: watchlistLocalDataSource,
    authRepository: Get.find<AuthRepository>(),
  );

  Get.put<MovieRepository>(repository, permanent: true);
}
