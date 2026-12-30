import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';

class CameraPermissionWidget extends StatelessWidget {
  const CameraPermissionWidget({
    super.key,
    required this.isPermanentlyDenied,
    required this.onRequestPermission,
  });

  final bool isPermanentlyDenied;
  final VoidCallback onRequestPermission;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.duwitkuColors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: DuwitkuCard(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                ),
                child: Icon(
                  Icons.camera_alt_outlined,
                  size: 34,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                isPermanentlyDenied
                    ? 'Izin Kamera Ditolak'
                    : 'Izin Kamera Diperlukan',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                isPermanentlyDenied
                    ? 'Silakan buka pengaturan aplikasi untuk mengaktifkan izin kamera.'
                    : 'Aplikasi memerlukan akses ke kamera untuk mengambil foto struk.',
                style: AppTypography.caption(
                  context,
                  color: colors.subtleText,
                ).copyWith(fontSize: 13, height: 1.45),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onRequestPermission,
                  icon: Icon(
                    isPermanentlyDenied
                        ? Icons.settings_outlined
                        : Icons.camera_alt_outlined,
                  ),
                  label: Text(
                    isPermanentlyDenied ? 'Buka Pengaturan' : 'Berikan Izin',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
