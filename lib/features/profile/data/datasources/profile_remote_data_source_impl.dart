import 'package:dio/dio.dart';

import '../models/account_profile_model.dart';
import 'profile_remote_data_source.dart';

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl(this._dio);

  final Dio _dio;

  @override
  Future<AccountProfileModel> fetchProfile({required String sessionId}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/account',
      queryParameters: {'session_id': sessionId},
    );
    final data = response.data;
    if (data == null) {
      throw StateError('Failed to load profile.');
    }
    return AccountProfileModel.fromJson(data);
  }
}
