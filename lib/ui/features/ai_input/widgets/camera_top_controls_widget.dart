import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';

class CameraTopControlsWidget extends StatelessWidget {
  const CameraTopControlsWidget({
    super.key,
    required this.isFlashOn,
    required this.onFlashToggle,
    required this.onClose,
  });

  final bool isFlashOn;
  final VoidCallback onFlashToggle;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final scrimBg = colorScheme.scrim.withValues(alpha: 0.55);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              onPressed: onClose,
              tooltip: 'Tutup',
              icon: const Icon(Icons.close_rounded),
              style: IconButton.styleFrom(
                backgroundColor: scrimBg,
                foregroundColor: colors.onHero,
              ),
            ),
            IconButton(
              onPressed: onFlashToggle,
              tooltip: isFlashOn ? 'Matikan flash' : 'Nyalakan flash',
              icon: Icon(
                isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              ),
              style: IconButton.styleFrom(
                backgroundColor: isFlashOn ? colorScheme.primary : scrimBg,
                foregroundColor: isFlashOn
                    ? colorScheme.onPrimary
                    : colors.onHero,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
