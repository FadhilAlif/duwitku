import 'package:duwitku/domain/models/ai_chat_models.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';

/// Kartu pilihan provider AI (Server / Gemini BYOK / Claude BYOK).
class AiProviderOptionTile extends StatelessWidget {
  const AiProviderOptionTile({
    super.key,
    required this.type,
    required this.selected,
    required this.isReady,
    required this.onTap,
  });

  final AiProviderType type;
  final bool selected;
  final bool isReady;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final subtitle = switch (type) {
      AiProviderType.duwitkuServer => 'Pakai Edge Function Supabase Duwitku',
      AiProviderType.byokGemini =>
        isReady ? 'API key tersimpan aman' : 'Belum ada API key Gemini',
      AiProviderType.byokClaude =>
        isReady ? 'API key tersimpan aman' : 'Belum ada API key Claude',
    };

    return Material(
      color: selected
          ? colorScheme.primaryContainer.withValues(alpha: 0.55)
          : colors.surfaceMuted,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(
          color: selected ? colorScheme.primary : colors.cardBorder,
          width: selected ? 1.5 : 1,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: ValueKey('ai_provider_option_${type.storageValue}'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? colorScheme.primary : colors.subtleText,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      type.displayName,
                      style: AppTypography.cardTitle(context),
                    ),
                    Text(
                      subtitle,
                      style: AppTypography.caption(
                        context,
                        color: colors.subtleText,
                      ),
                    ),
                  ],
                ),
              ),
              if (type != AiProviderType.duwitkuServer)
                Icon(
                  isReady ? Icons.verified_rounded : Icons.key_outlined,
                  size: 18,
                  color: isReady ? colors.income : colors.warning,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bagian input model & API key BYOK untuk Gemini maupun Claude.
class AiByokKeySection extends StatelessWidget {
  const AiByokKeySection({
    super.key,
    required this.title,
    required this.keyFieldKey,
    required this.saveButtonKey,
    required this.hintText,
    required this.controller,
    required this.obscure,
    required this.hasStoredKey,
    required this.isSaving,
    required this.models,
    required this.selectedModel,
    required this.onToggleObscure,
    required this.onModelSelected,
    required this.onSave,
    required this.onDelete,
  });

  final String title;
  final Key keyFieldKey;
  final Key saveButtonKey;
  final String hintText;
  final TextEditingController controller;
  final bool obscure;
  final bool hasStoredKey;
  final bool isSaving;
  final List<String> models;
  final String selectedModel;
  final VoidCallback onToggleObscure;
  final ValueChanged<String> onModelSelected;
  final VoidCallback onSave;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: AppTypography.cardTitle(context)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final model in models)
                ChoiceChip(
                  label: Text(model),
                  selected: selectedModel == model,
                  onSelected: (_) => onModelSelected(model),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            key: keyFieldKey,
            controller: controller,
            obscureText: obscure,
            decoration: InputDecoration(
              hintText: hasStoredKey ? 'Ganti API key tersimpan...' : hintText,
              isDense: true,
              suffixIcon: IconButton(
                onPressed: onToggleObscure,
                icon: Icon(
                  obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: FilledButton(
                  key: saveButtonKey,
                  onPressed: isSaving ? null : onSave,
                  child: const Text('Simpan Key'),
                ),
              ),
              if (hasStoredKey) ...[
                const SizedBox(width: AppSpacing.sm),
                OutlinedButton(
                  onPressed: isSaving ? null : onDelete,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colorScheme.error,
                  ),
                  child: const Text('Hapus Key'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
