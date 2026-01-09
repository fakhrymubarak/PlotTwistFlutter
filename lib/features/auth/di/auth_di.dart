import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';

import '../../../core/db/app_database.dart';
import '../data/datasources/auth_local_data_source.dart';
import '../data/datasources/auth_remote_data_source.dart';
import '../data/repositories/auth_repository_impl.dart';
import '../domain/repositories/auth_repository.dart';

/// Registers all auth-related dependencies.
void registerAuthDependencies({required Dio dio}) {
  // Secure storage
  if (!Get.isRegistered<FlutterSecureStorage>()) {
    const secureStorage = FlutterSecureStorage();
    Get.put<FlutterSecureStorage>(secureStorage, permanent: true);
  }

  // Data sources
  if (!Get.isRegistered<AuthRemoteDataSource>()) {
    Get.put<AuthRemoteDataSource>(
      AuthRemoteDataSource(dio: dio),
      permanent: true,
    );
  }

  if (!Get.isRegistered<AuthLocalDataSource>()) {
    Get.put<AuthLocalDataSource>(
      AuthLocalDataSource(secureStorage: Get.find<FlutterSecureStorage>()),
      permanent: true,
    );
  }

  // Repository
  if (!Get.isRegistered<AuthRepository>()) {
    Get.put<AuthRepository>(
      AuthRepositoryImpl(
        remoteDataSource: Get.find<AuthRemoteDataSource>(),
        localDataSource: Get.find<AuthLocalDataSource>(),
        database: Get.find<AppDatabase>(),
      ),
      permanent: true,
    );
  }
}
