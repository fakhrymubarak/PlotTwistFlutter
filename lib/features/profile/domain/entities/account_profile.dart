class AccountProfile {
  const AccountProfile({
    required this.id,
    required this.username,
    this.name,
    this.avatarPath,
    this.gravatarHash,
  });

  final int id;
  final String username;
  final String? name;
  final String? avatarPath;
  final String? gravatarHash;

  String get displayName =>
      (name != null && name!.trim().isNotEmpty) ? name! : username;
}
