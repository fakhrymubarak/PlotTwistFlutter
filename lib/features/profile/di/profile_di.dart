import 'package:dio/dio.dart';
import 'package:get/get.dart';

import '../../auth/domain/repositories/auth_repository.dart';
import '../data/datasources/profile_remote_data_source.dart';
import '../data/datasources/profile_remote_data_source_impl.dart';
import '../data/repositories/profile_repository_impl.dart';
import '../domain/repositories/profile_repository.dart';

void registerProfileDependencies({required Dio dio}) {
  if (Get.isRegistered<ProfileRepository>()) {
    return;
  }

  if (!Get.isRegistered<ProfileRemoteDataSource>()) {
    Get.put<ProfileRemoteDataSource>(
      ProfileRemoteDataSourceImpl(dio),
      permanent: true,
    );
  }

  Get.put<ProfileRepository>(
    ProfileRepositoryImpl(
      remoteDataSource: Get.find<ProfileRemoteDataSource>(),
      authRepository: Get.find<AuthRepository>(),
    ),
    permanent: true,
  );
}
