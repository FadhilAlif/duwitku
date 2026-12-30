import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/gemini_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:duwitku/ui/core/widgets/duwitku_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceInputScreen extends ConsumerStatefulWidget {
  const VoiceInputScreen({super.key});

  @override
  ConsumerState<VoiceInputScreen> createState() => _VoiceInputScreenState();
}

enum _VoiceStatus { idle, listening, processing }

class _VoiceInputScreenState extends ConsumerState<VoiceInputScreen> {
  static const _placeholder = 'Tekan tombol mikrofon dan mulai bicara...';

  late final stt.SpeechToText _speech;
  _VoiceStatus _status = _VoiceStatus.idle;
  String _transcript = '';
  String? _errorMessage;
  bool _hasSpeech = false;

  bool get _isListening => _status == _VoiceStatus.listening;
  bool get _isProcessing => _status == _VoiceStatus.processing;
  bool get _hasTranscript => _transcript.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
    _initSpeech();
  }

  @override
  void dispose() {
    // Hentikan pengenalan suara saat meninggalkan layar.
    if (_hasSpeech) {
      _speech.cancel();
    }
    super.dispose();
  }

  Future<void> _initSpeech() async {
    try {
      final available = await _speech.initialize(
        onStatus: (status) {
          if (!mounted) return;
          if ((status == 'notListening' || status == 'done') && _isListening) {
            setState(() => _status = _VoiceStatus.idle);
          }
        },
        onError: (error) {
          if (!mounted) return;
          setState(() {
            if (_isListening) _status = _VoiceStatus.idle;
            if (error.errorMsg != 'error_speech_timeout' &&
                error.errorMsg != 'error_no_match') {
              _errorMessage = 'Error: ${error.errorMsg}';
            }
          });
        },
      );
      if (!mounted) return;
      setState(() => _hasSpeech = available);
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Gagal inisialisasi suara: $e');
    }
  }

  Future<void> _toggleListening() async {
    if (_isProcessing) return;

    if (_isListening) {
      await _speech.stop();
      if (!mounted) return;
      setState(() => _status = _VoiceStatus.idle);
      return;
    }

    if (!_hasSpeech) {
      await _initSpeech();
      if (!mounted) return;
      if (!_hasSpeech) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fitur suara tidak tersedia')),
        );
        return;
      }
    }

    setState(() {
      _status = _VoiceStatus.listening;
      _transcript = '';
      _errorMessage = null;
    });

    await _speech.listen(
      onResult: (val) {
        if (!mounted) return;
        setState(() => _transcript = val.recognizedWords);
      },
      localeId: 'id_ID',
      listenOptions: stt.SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        listenMode: stt.ListenMode.confirmation,
      ),
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 5),
    );
  }

  Future<void> _processTransaction() async {
    if (_isProcessing) return; // BR-11
    if (!_hasTranscript) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Mohon bicara terlebih dahulu')),
      );
      return;
    }

    final text = _transcript.trim();
    if (_isListening) await _speech.stop();
    if (!mounted) return;
    setState(() => _status = _VoiceStatus.processing);

    try {
      final categories = await ref.read(categoriesStreamProvider.future);
      final wallets = await ref.read(walletsStreamProvider.future);

      final items = await ref
          .read(geminiServiceProvider)
          .analyzeTransactionFromText(
            text: text,
            categories: categories,
            wallets: wallets,
          );

      if (!mounted) return;
      context.push(
        '/batch_review',
        extra: {'items': items, 'sourceType': SourceType.voiceInput},
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memproses: $e'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _status = _VoiceStatus.idle);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final colors = context.duwitkuColors;

    final (statusLabel, statusBg, statusFg, statusIcon) = switch (_status) {
      _VoiceStatus.listening => (
        'Mendengarkan...',
        colorScheme.errorContainer,
        colorScheme.error,
        Icons.graphic_eq_rounded,
      ),
      _VoiceStatus.processing => (
        'Memproses AI...',
        colorScheme.primaryContainer,
        colorScheme.primary,
        Icons.auto_awesome_rounded,
      ),
      _VoiceStatus.idle => (
        'Siap Merekam',
        colors.surfaceMuted,
        colors.subtleText,
        Icons.mic_none_rounded,
      ),
    };

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(title: const Text('Input Suara'), centerTitle: true),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 16, color: statusFg),
                    const SizedBox(width: 6),
                    Text(
                      statusLabel,
                      style: AppTypography.caption(
                        context,
                        color: statusFg,
                      ).copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                'Sebutkan transaksi Anda',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Contoh: "Beli Nasi Goreng 25 ribu pakai Gopay"',
                textAlign: TextAlign.center,
                style: AppTypography.caption(
                  context,
                  color: colors.subtleText,
                ).copyWith(fontSize: 13),
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                    border: Border.all(
                      color: _isListening
                          ? colorScheme.primary
                          : colors.cardBorder,
                      width: _isListening ? 2 : 1,
                    ),
                  ),
                  child: DuwitkuCard(
                    showBorder: false,
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Stack(
                      children: [
                        Center(
                          child: SingleChildScrollView(
                            child: Text(
                              _hasTranscript
                                  ? _transcript
                                  : (_isListening
                                        ? 'Silakan bicara sekarang...'
                                        : (_errorMessage ?? _placeholder)),
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: !_hasTranscript
                                    ? colors.subtleText
                                    : colorScheme.onSurface,
                                fontWeight: _hasTranscript
                                    ? FontWeight.w600
                                    : FontWeight.w400,
                                height: 1.5,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        if (_hasTranscript && !_isListening && !_isProcessing)
                          Positioned(
                            top: 0,
                            right: 0,
                            child: IconButton(
                              tooltip: 'Hapus teks',
                              icon: Icon(
                                Icons.close_rounded,
                                color: colors.subtleText,
                              ),
                              onPressed: () => setState(() => _transcript = ''),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              GestureDetector(
                onTap: _isProcessing ? null : _toggleListening,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  width: _isListening ? 112 : 104,
                  height: _isListening ? 112 : 104,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: _isListening
                        ? null
                        : LinearGradient(
                            colors: [
                              colors.heroGradientStart,
                              colors.heroGradientEnd,
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                    color: _isListening ? colorScheme.error : null,
                    boxShadow: [
                      BoxShadow(
                        color:
                            (_isListening
                                    ? colorScheme.error
                                    : colorScheme.primary)
                                .withValues(alpha: _isListening ? 0.35 : 0.25),
                        blurRadius: _isListening ? 32 : 22,
                        spreadRadius: _isListening ? 6 : 2,
                      ),
                    ],
                  ),
                  child: Icon(
                    _isListening ? Icons.stop_rounded : Icons.mic_rounded,
                    color: colors.onHero,
                    size: 46,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: (!_hasTranscript || _isProcessing)
                      ? null
                      : _processTransaction,
                  icon: _isProcessing
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colorScheme.onPrimary,
                          ),
                        )
                      : const Icon(Icons.auto_awesome_rounded),
                  label: Text(
                    _isProcessing ? 'Sedang Memproses...' : 'Proses Transaksi',
                  ),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppSpacing.md + 2,
                    ),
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
