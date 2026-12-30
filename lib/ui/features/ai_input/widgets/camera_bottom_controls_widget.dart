import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';

class CameraBottomControlsWidget extends StatelessWidget {
  const CameraBottomControlsWidget({
    super.key,
    required this.onCapture,
    required this.onSwitchCamera,
    required this.onPickFromGallery,
    this.isLoading = false,
  });

  final VoidCallback onCapture;
  final VoidCallback onSwitchCamera;
  final VoidCallback onPickFromGallery;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final scrimButtonBg = colorScheme.scrim.withValues(alpha: 0.55);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              onPressed: isLoading ? null : onPickFromGallery,
              tooltip: 'Pilih dari galeri',
              icon: const Icon(Icons.photo_library_outlined),
              iconSize: 26,
              style: IconButton.styleFrom(
                backgroundColor: scrimButtonBg,
                foregroundColor: colors.onHero,
                disabledBackgroundColor: colorScheme.scrim.withValues(
                  alpha: 0.3,
                ),
                disabledForegroundColor: colors.onHero.withValues(alpha: 0.45),
                padding: const EdgeInsets.all(AppSpacing.md),
              ),
            ),
            Semantics(
              button: true,
              label: 'Ambil foto struk',
              child: GestureDetector(
                onTap: isLoading ? null : onCapture,
                child: Container(
                  width: 76,
                  height: 76,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: colors.onHero, width: 3),
                  ),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.onHero,
                    ),
                    child: isLoading
                        ? Center(
                            child: SizedBox(
                              width: 26,
                              height: 26,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: colorScheme.primary,
                              ),
                            ),
                          )
                        : null,
                  ),
                ),
              ),
            ),
            IconButton(
              onPressed: isLoading ? null : onSwitchCamera,
              tooltip: 'Ganti kamera',
              icon: const Icon(Icons.cameraswitch_outlined),
              iconSize: 26,
              style: IconButton.styleFrom(
                backgroundColor: scrimButtonBg,
                foregroundColor: colors.onHero,
                disabledBackgroundColor: colorScheme.scrim.withValues(
                  alpha: 0.3,
                ),
                disabledForegroundColor: colors.onHero.withValues(alpha: 0.45),
                padding: const EdgeInsets.all(AppSpacing.md),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
