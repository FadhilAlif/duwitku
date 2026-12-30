import 'package:duwitku/core/providers/auth_provider.dart';
import 'package:duwitku/core/providers/profile_provider.dart';
import 'package:duwitku/domain/models/user_profile.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:skeletonizer/skeletonizer.dart';

class ProfileHeader extends ConsumerWidget {
  const ProfileHeader({super.key});

  String? _initialFrom(String? name) {
    final trimmed = name?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    return trimmed.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.duwitkuColors;
    final profileAsync = ref.watch(profileStreamProvider);
    final isLoading = profileAsync.isLoading;

    final profile = isLoading
        ? UserProfile(
            id: 'dummy',
            displayName: 'Nama Pengguna',
            email: 'user@email.com',
          )
        : profileAsync.asData?.value ??
              UserProfile(
                id: 'fallback',
                displayName: 'Pengguna Duwitku',
                email: 'Tidak ada Email',
              );

    final user = ref.watch(currentUserProvider);
    final userAvatarUrl = user?.userMetadata?['avatar_url'] as String?;
    final userName = (profile.displayName?.trim().isNotEmpty ?? false)
        ? profile.displayName!.trim()
        : 'Pengguna Duwitku';
    final userEmail = (profile.email?.trim().isNotEmpty ?? false)
        ? profile.email!.trim()
        : (user?.email ?? 'Tidak ada Email');
    final isWaConnected =
        profile.phoneNumber != null && profile.phoneNumber!.trim().isNotEmpty;
    final initial = _initialFrom(profile.displayName);

    return Skeletonizer(
      enabled: isLoading,
      child: Padding(
        padding: const EdgeInsets.only(top: AppSpacing.sm),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colorScheme.primary.withValues(alpha: 0.25),
                      width: 2.5,
                    ),
                  ),
                  child: CircleAvatar(
                    radius: 42,
                    backgroundColor: colorScheme.primaryContainer,
                    backgroundImage: userAvatarUrl != null
                        ? NetworkImage(userAvatarUrl)
                        : null,
                    child: userAvatarUrl == null
                        ? (initial != null
                              ? Text(
                                  initial,
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        color: colorScheme.onPrimaryContainer,
                                        fontWeight: FontWeight.w800,
                                      ),
                                )
                              : Icon(
                                  Icons.person_rounded,
                                  size: 40,
                                  color: colorScheme.onPrimaryContainer,
                                ))
                        : null,
                  ),
                ),
                if (isWaConnected)
                  Positioned(
                    right: 2,
                    bottom: 2,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: colors.income,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colorScheme.surface,
                          width: 2.5,
                        ),
                      ),
                      child: Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: colors.onHero,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              userName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              userEmail,
              textAlign: TextAlign.center,
              style: AppTypography.caption(
                context,
                color: colors.subtleText,
              ).copyWith(fontSize: 13),
            ),
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: () => context.push('/edit_profile'),
              icon: const Icon(Icons.edit_outlined, size: 16),
              label: const Text('Edit Profil'),
              style: OutlinedButton.styleFrom(
                shape: const StadiumBorder(),
                side: BorderSide(color: colors.cardBorder),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
