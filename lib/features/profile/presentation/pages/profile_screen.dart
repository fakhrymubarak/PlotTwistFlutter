import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

import '../../../../core/config/tmdb_config.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';
import '../../domain/entities/account_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../domain/usecases/get_profile.dart';
import '../bloc/profile_bloc.dart';
import '../bloc/profile_event.dart';
import '../bloc/profile_state.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late final ProfileBloc _bloc;

  @override
  void initState() {
    super.initState();
    final repository = Get.find<ProfileRepository>();
    _bloc = ProfileBloc(getProfile: GetProfile(repository))
      ..add(const ProfileRequested());
  }

  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is Unauthenticated) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Profile')),
        body: SafeArea(
          child: BlocBuilder<ProfileBloc, ProfileState>(
            bloc: _bloc,
            builder: (context, state) {
              if (state is ProfileLoading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (state is ProfileError) {
                return _ProfileErrorView(
                  message: state.message,
                  onRetry: () => _bloc.add(const ProfileRequested()),
                );
              }
              if (state is ProfileLoaded) {
                return _ProfileLoadedView(profile: state.profile);
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}

class _ProfileLoadedView extends StatelessWidget {
  const _ProfileLoadedView({required this.profile});

  final AccountProfile profile;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = _avatarUrl(profile);
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 12),
          _AvatarView(avatarUrl: avatarUrl, name: profile.displayName),
          const SizedBox(height: 16),
          Text(
            profile.displayName,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 6),
          Text(
            '@${profile.username}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'TMDB ID: ${profile.id}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const Spacer(),
          BlocBuilder<AuthBloc, AuthState>(
            builder: (context, state) {
              final isLoading = state is AuthLoading;
              return SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: isLoading
                      ? null
                      : () {
                          context.read<AuthBloc>().add(const LogoutRequested());
                        },
                  icon: const Icon(Icons.logout),
                  label: Text(isLoading ? 'Logging out...' : 'Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE05656),
                    foregroundColor: Colors.white,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String? _avatarUrl(AccountProfile profile) {
    final avatarPath = profile.avatarPath;
    if (avatarPath != null && avatarPath.isNotEmpty) {
      return '${TmdbConfig.imageBaseUrl}$avatarPath';
    }
    final gravatarHash = profile.gravatarHash;
    if (gravatarHash != null && gravatarHash.isNotEmpty) {
      return 'https://www.gravatar.com/avatar/$gravatarHash?s=200';
    }
    return null;
  }
}

class _AvatarView extends StatelessWidget {
  const _AvatarView({required this.avatarUrl, required this.name});

  final String? avatarUrl;
  final String name;

  @override
  Widget build(BuildContext context) {
    if (avatarUrl == null) {
      return CircleAvatar(
        radius: 48,
        backgroundColor: const Color(0xFF1B3A57),
        child: Text(
          name.isNotEmpty ? name.characters.first.toUpperCase() : '?',
          style: const TextStyle(color: Colors.white, fontSize: 28),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(48),
      child: CachedNetworkImage(
        imageUrl: avatarUrl!,
        width: 96,
        height: 96,
        fit: BoxFit.cover,
        placeholder: (context, url) =>
            const Center(child: CircularProgressIndicator()),
        errorWidget: (context, url, error) => CircleAvatar(
          radius: 48,
          backgroundColor: const Color(0xFF1B3A57),
          child: Text(
            name.isNotEmpty ? name.characters.first.toUpperCase() : '?',
            style: const TextStyle(color: Colors.white, fontSize: 28),
          ),
        ),
      ),
    );
  }
}

class _ProfileErrorView extends StatelessWidget {
  const _ProfileErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              'Unable to load profile',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
