import 'package:duwitku/core/providers/ai_chat_provider.dart';
import 'package:duwitku/domain/models/ai_chat_models.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/features/ai_input/widgets/ai_provider_option_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Modal bottom sheet untuk memilih provider AI (Server / Gemini BYOK / Claude BYOK)
/// serta menyimpan API key secara terenkripsi di perangkat.
class AiProviderSettingsSheet extends ConsumerStatefulWidget {
  const AiProviderSettingsSheet({super.key});

  @override
  ConsumerState<AiProviderSettingsSheet> createState() =>
      _AiProviderSettingsSheetState();
}

class _AiProviderSettingsSheetState
    extends ConsumerState<AiProviderSettingsSheet> {
  final _geminiKeyController = TextEditingController();
  final _claudeKeyController = TextEditingController();
  bool _obscureGemini = true;
  bool _obscureClaude = true;
  bool _isSaving = false;

  static const _geminiModels = ['gemini-2.5-flash', 'gemini-2.5-pro'];
  static const _claudeModels = ['claude-sonnet-4-5', 'claude-haiku-4-5'];

  @override
  void dispose() {
    _geminiKeyController.dispose();
    _claudeKeyController.dispose();
    super.dispose();
  }

  Future<void> _saveKey({required bool isGemini}) async {
    if (_isSaving) return;
    final raw =
        (isGemini ? _geminiKeyController.text : _claudeKeyController.text)
            .trim();
    if (raw.isEmpty) return;

    setState(() => _isSaving = true);
    try {
      final notifier = ref.read(aiProviderConfigProvider.notifier);
      if (isGemini) {
        await notifier.saveGeminiSettings(apiKey: raw);
        _geminiKeyController.clear();
      } else {
        await notifier.saveClaudeSettings(apiKey: raw);
        _claudeKeyController.clear();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'API key ${isGemini ? 'Gemini' : 'Claude'} disimpan terenkripsi.',
          ),
          backgroundColor: context.duwitkuColors.income,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menyimpan API key ${isGemini ? 'Gemini' : 'Claude'}: $e',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _deleteKey({required bool isGemini}) async {
    if (_isSaving) return;
    setState(() => _isSaving = true);
    try {
      final notifier = ref.read(aiProviderConfigProvider.notifier);
      if (isGemini) {
        await notifier.clearGeminiKey();
      } else {
        await notifier.clearClaudeKey();
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'API key ${isGemini ? 'Gemini' : 'Claude'} dihapus dari perangkat.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menghapus API key ${isGemini ? 'Gemini' : 'Claude'}: $e',
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final config =
        ref.watch(aiProviderConfigProvider).asData?.value ??
        const AiProviderConfig();
    final includeContext = ref.watch(aiChatProvider).includeFinancialContext;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Pengaturan Provider AI',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            Text(
              'Gunakan cloud Duwitku atau kunci API pribadi Anda (BYOK).',
              style: AppTypography.caption(context, color: colors.subtleText),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final type in AiProviderType.values)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: AiProviderOptionTile(
                  type: type,
                  selected: config.provider == type,
                  isReady: switch (type) {
                    AiProviderType.duwitkuServer => true,
                    AiProviderType.byokGemini => config.hasGeminiKey,
                    AiProviderType.byokClaude => config.hasClaudeKey,
                  },
                  onTap: () => ref
                      .read(aiProviderConfigProvider.notifier)
                      .selectProvider(type),
                ),
              ),
            if (config.provider == AiProviderType.byokGemini) ...[
              const SizedBox(height: AppSpacing.sm),
              AiByokKeySection(
                title: 'Konfigurasi Gemini (BYOK)',
                keyFieldKey: const ValueKey('byok_gemini_key_field'),
                saveButtonKey: const ValueKey('byok_gemini_save_button'),
                hintText: 'Tempel API key Google AI Studio',
                controller: _geminiKeyController,
                obscure: _obscureGemini,
                hasStoredKey: config.hasGeminiKey,
                isSaving: _isSaving,
                models: _geminiModels,
                selectedModel: config.geminiModel,
                onToggleObscure: () =>
                    setState(() => _obscureGemini = !_obscureGemini),
                onModelSelected: (m) => ref
                    .read(aiProviderConfigProvider.notifier)
                    .saveGeminiSettings(model: m),
                onSave: () => _saveKey(isGemini: true),
                onDelete: () => _deleteKey(isGemini: true),
              ),
            ],
            if (config.provider == AiProviderType.byokClaude) ...[
              const SizedBox(height: AppSpacing.sm),
              AiByokKeySection(
                title: 'Konfigurasi Claude (BYOK)',
                keyFieldKey: const ValueKey('byok_claude_key_field'),
                saveButtonKey: const ValueKey('byok_claude_save_button'),
                hintText: 'Tempel API key Anthropic Console',
                controller: _claudeKeyController,
                obscure: _obscureClaude,
                hasStoredKey: config.hasClaudeKey,
                isSaving: _isSaving,
                models: _claudeModels,
                selectedModel: config.claudeModel,
                onToggleObscure: () =>
                    setState(() => _obscureClaude = !_obscureClaude),
                onModelSelected: (m) => ref
                    .read(aiProviderConfigProvider.notifier)
                    .saveClaudeSettings(model: m),
                onSave: () => _saveKey(isGemini: false),
                onDelete: () => _deleteKey(isGemini: false),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: Text(
                'Sertakan Ringkasan Keuangan Saya',
                style: AppTypography.cardTitle(context),
              ),
              subtitle: Text(
                'Kirim total aset, arus kas, anggaran & 15 transaksi terbaru (tanpa email/no. WA).',
                style: AppTypography.caption(context, color: colors.subtleText),
              ),
              value: includeContext,
              onChanged: (value) => ref
                  .read(aiChatProvider.notifier)
                  .setIncludeFinancialContext(value),
            ),
            const SizedBox(height: AppSpacing.xs),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              ),
              child: Row(
                children: [
                  Icon(Icons.lock_outline_rounded, color: colorScheme.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      'API key BYOK dienkripsi di perangkat (Keystore/Keychain) dan tidak pernah dikirim ke server Duwitku.',
                      style: AppTypography.caption(
                        context,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
