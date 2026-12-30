import 'package:duwitku/data/services/camera_controller.dart';
import 'package:duwitku/ui/core/theme/app_spacing.dart';
import 'package:duwitku/ui/core/theme/app_typography.dart';
import 'package:duwitku/ui/core/theme/duwitku_colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'widgets/camera_bottom_controls_widget.dart';
import 'widgets/camera_error_widget.dart';
import 'widgets/camera_permission_widget.dart';
import 'widgets/camera_preview_widget.dart';
import 'widgets/camera_top_controls_widget.dart';

class ScanStrukScreen extends StatefulWidget {
  const ScanStrukScreen({super.key});

  @override
  State<ScanStrukScreen> createState() => _ScanStrukScreenState();
}

class _ScanStrukScreenState extends State<ScanStrukScreen>
    with WidgetsBindingObserver {
  late CameraNotifier _cameraNotifier;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cameraNotifier = CameraNotifier();
    _cameraNotifier.addListener(_onCameraStateChanged);
    _initializeCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    // Handle app lifecycle to prevent camera crashes
    if (_cameraNotifier.isDisposed) return;

    switch (state) {
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        _cameraNotifier.pauseCamera();
        break;
      case AppLifecycleState.resumed:
        if (mounted && _cameraNotifier.state.isInitialized) {
          _cameraNotifier.resumeCamera();
        }
        break;
      case AppLifecycleState.hidden:
        break;
    }
  }

  void _onCameraStateChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _initializeCamera() async {
    if (!mounted) return;
    try {
      await _cameraNotifier.initializeCamera();
    } catch (e) {
      debugPrint('Camera initialization error: $e');
    }
  }

  Future<void> _handleCapture() async {
    final imagePath = await _cameraNotifier.takePicture();
    if (imagePath != null && mounted) {
      _navigateToPreview(imagePath);
    }
  }

  Future<void> _handlePickFromGallery() async {
    final imagePath = await _cameraNotifier.pickImageFromGallery();
    if (imagePath != null && mounted) {
      _navigateToPreview(imagePath);
    }
  }

  void _navigateToPreview(String imagePath) {
    if (!mounted) return;

    _cameraNotifier.pauseCamera();
    context.push('/scan_struk/preview', extra: imagePath).then((_) {
      if (mounted && !_cameraNotifier.isDisposed) {
        _cameraNotifier.resumeCamera();
      }
    });
  }

  Future<void> _handlePermissionRequest() async {
    final state = _cameraNotifier.state;
    if (state.isPermanentlyDenied) {
      await openAppSettings();
    } else {
      await _initializeCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraNotifier.removeListener(_onCameraStateChanged);
    _cameraNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;
    final state = _cameraNotifier.state;
    final cameraController = _cameraNotifier.cameraController;

    return Scaffold(
      backgroundColor: colorScheme.scrim,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (state.isLoading)
            Center(child: CircularProgressIndicator(color: colors.onHero))
          else if (!state.hasPermission)
            CameraPermissionWidget(
              isPermanentlyDenied: state.isPermanentlyDenied,
              onRequestPermission: _handlePermissionRequest,
            )
          else if (state.errorMessage != null && !state.isInitialized)
            CameraErrorWidget(
              errorMessage: state.errorMessage!,
              onRetry: _initializeCamera,
            )
          else if (state.isInitialized && cameraController != null)
            Center(
              child: CameraPreviewWidget(cameraController: cameraController),
            )
          else
            Center(child: CircularProgressIndicator(color: colors.onHero)),

          if (state.isInitialized && cameraController != null)
            _buildCameraOverlay(context),

          if (state.isInitialized && cameraController != null)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SafeArea(
                child: CameraTopControlsWidget(
                  isFlashOn: state.isFlashOn,
                  onFlashToggle: _cameraNotifier.toggleFlash,
                  onClose: () => context.pop(),
                ),
              ),
            ),

          if (state.isInitialized && cameraController != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: CameraBottomControlsWidget(
                onCapture: _handleCapture,
                onSwitchCamera: _cameraNotifier.switchCamera,
                onPickFromGallery: _handlePickFromGallery,
                isLoading: state.isLoading,
              ),
            ),

          if (state.errorMessage != null && state.isInitialized)
            Positioned(
              bottom: 150,
              left: AppSpacing.lg,
              right: AppSpacing.lg,
              child: Material(
                color: colorScheme.surface.withAlpha(0),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: colorScheme.error,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: colorScheme.onError),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          state.errorMessage!,
                          style: AppTypography.caption(
                            context,
                            color: colorScheme.onError,
                          ).copyWith(fontSize: 13),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: colorScheme.onError),
                        onPressed: _cameraNotifier.clearError,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCameraOverlay(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final colors = context.duwitkuColors;

    return Stack(
      fit: StackFit.expand,
      children: [
        CustomPaint(
          painter: ScannerOverlayPainter(
            scrimColor: colorScheme.scrim.withValues(alpha: 0.55),
            cornerColor: colors.heroGradientEnd,
          ),
        ),
        SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 92),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.lg,
                  vertical: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.scrim.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
                  border: Border.all(
                    color: colors.onHero.withValues(alpha: 0.2),
                  ),
                ),
                child: Text(
                  'Posisikan struk dalam bingkai',
                  style: AppTypography.caption(
                    context,
                    color: colors.onHero,
                  ).copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              const Spacer(),
              const Spacer(),
              const SizedBox(height: 180),
            ],
          ),
        ),
      ],
    );
  }
}

class ScannerOverlayPainter extends CustomPainter {
  const ScannerOverlayPainter({
    required this.scrimColor,
    required this.cornerColor,
  });

  final Color scrimColor;
  final Color cornerColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = scrimColor;

    final scanWidth = size.width * 0.85;
    final scanHeight = size.height * 0.6;
    final scanRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 - 40),
      width: scanWidth,
      height: scanHeight,
    );

    canvas.drawPath(
      Path.combine(
        PathOperation.difference,
        Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height)),
        Path()..addRRect(
          RRect.fromRectAndRadius(scanRect, const Radius.circular(16)),
        ),
      ),
      paint,
    );

    final borderPaint = Paint()
      ..color = cornerColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round;

    const cornerLength = 40.0;

    // Top Left
    canvas.drawPath(
      Path()
        ..moveTo(scanRect.left, scanRect.top + cornerLength)
        ..lineTo(scanRect.left, scanRect.top)
        ..lineTo(scanRect.left + cornerLength, scanRect.top),
      borderPaint,
    );

    // Top Right
    canvas.drawPath(
      Path()
        ..moveTo(scanRect.right - cornerLength, scanRect.top)
        ..lineTo(scanRect.right, scanRect.top)
        ..lineTo(scanRect.right, scanRect.top + cornerLength),
      borderPaint,
    );

    // Bottom Right
    canvas.drawPath(
      Path()
        ..moveTo(scanRect.right, scanRect.bottom - cornerLength)
        ..lineTo(scanRect.right, scanRect.bottom)
        ..lineTo(scanRect.right - cornerLength, scanRect.bottom),
      borderPaint,
    );

    // Bottom Left
    canvas.drawPath(
      Path()
        ..moveTo(scanRect.left + cornerLength, scanRect.bottom)
        ..lineTo(scanRect.left, scanRect.bottom)
        ..lineTo(scanRect.left, scanRect.bottom - cornerLength),
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(covariant ScannerOverlayPainter oldDelegate) =>
      oldDelegate.scrimColor != scrimColor ||
      oldDelegate.cornerColor != cornerColor;
}
