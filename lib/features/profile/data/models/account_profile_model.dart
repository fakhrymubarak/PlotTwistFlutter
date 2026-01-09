import '../../domain/entities/account_profile.dart';

class AccountProfileModel extends AccountProfile {
  const AccountProfileModel({
    required super.id,
    required super.username,
    super.name,
    super.avatarPath,
    super.gravatarHash,
  });

  factory AccountProfileModel.fromJson(Map<String, dynamic> json) {
    final avatar = json['avatar'] as Map<String, dynamic>?;
    final gravatar = avatar?['gravatar'] as Map<String, dynamic>?;
    final tmdb = avatar?['tmdb'] as Map<String, dynamic>?;
    final gravatarHash = gravatar?['hash'] as String?;
    final avatarPath = tmdb?['avatar_path'] as String?;

    return AccountProfileModel(
      id: json['id'] as int,
      username: json['username'] as String? ?? '',
      name: json['name'] as String?,
      avatarPath: avatarPath,
      gravatarHash: gravatarHash,
    );
  }
}
