import 'package:go_router/go_router.dart';
import 'package:duwitku/core/providers/category_provider.dart';
import 'package:duwitku/core/providers/gemini_provider.dart';
import 'package:duwitku/core/providers/wallet_provider.dart';
import 'package:duwitku/domain/models/transaction.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Input Suara'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              'Sebutkan transaksi Anda',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Contoh: "Beli Nasi Goreng 25 ribu pakai Gopay"',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 32),

            // Text Output Area
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.5,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _isListening
                        ? theme.colorScheme.primary
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _hasTranscript
                        ? _transcript
                        : (_isListening
                              ? 'Mendengarkan...'
                              : (_errorMessage ?? _placeholder)),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: !_hasTranscript
                          ? theme.colorScheme.onSurfaceVariant
                          : theme.colorScheme.onSurface,
                      fontSize: 18,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Mic Button
            GestureDetector(
              onTap: _isProcessing ? null : _toggleListening,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isListening
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                  boxShadow: [
                    BoxShadow(
                      color:
                          (_isListening
                                  ? theme.colorScheme.error
                                  : theme.colorScheme.primary)
                              .withValues(alpha: 0.3),
                      blurRadius: 30,
                      spreadRadius: 5,
                    ),
                  ],
                ),
                child: Icon(
                  _isListening ? Icons.stop : Icons.mic,
                  color: Colors.white,
                  size: 48,
                ),
              ),
            ),

            const SizedBox(height: 40),

            // Process Button
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: (!_hasTranscript || _isProcessing)
                    ? null
                    : _processTransaction,
                icon: _isProcessing
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.check_circle),
                label: Text(
                  _isProcessing ? 'Sedang Memproses...' : 'Proses Transaksi',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
