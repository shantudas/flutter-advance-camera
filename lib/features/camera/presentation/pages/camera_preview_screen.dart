import 'package:advanced_camera/features/sync/presentation/pages/pending_uploads_screen.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:permission_handler/permission_handler.dart';
import '../bloc/camera/camera_bloc.dart';
import '../bloc/camera/camera_event.dart';
import '../bloc/camera/camera_state.dart';
import '../widgets/capture_button.dart';
import '../widgets/focus_indicator_widget.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/zoom_preset_buttons.dart';
import '../widgets/zoom_slider_widget.dart';
import '../widgets/error_widget.dart' as app_error;

/// Camera Preview Screen with zoom controls and tap-to-focus
class CameraPreviewScreen extends StatefulWidget {
  final String batchId;

  const CameraPreviewScreen({super.key, required this.batchId});

  @override
  State<CameraPreviewScreen> createState() => _CameraPreviewScreenState();
}

class _CameraPreviewScreenState extends State<CameraPreviewScreen> {
  double _currentScale = 1.0;
  double _baseScale = 1.0;
  CameraBloc? _cameraBloc;

  @override
  void initState() {
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_cameraBloc == null) {
      _cameraBloc = context.read<CameraBloc>();
      // Initialize camera when screen loads
      _cameraBloc!.add(const InitializeCameraEvent());
    }
  }

  @override
  void dispose() {
    // Dispose camera when screen is disposed
    _cameraBloc?.add(const DisposeCamera());
    super.dispose();
  }

  void _handleScaleStart(ScaleStartDetails details, CameraReady state) {
    _baseScale = state.currentZoomLevel;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details, CameraReady state) {
    // Calculate new zoom level based on pinch gesture
    _currentScale = _baseScale * details.scale;
    final clampedZoom = _currentScale.clamp(
      state.minZoomLevel,
      state.maxZoomLevel,
    );
    context.read<CameraBloc>().add(SetZoomEvent(clampedZoom));
  }

  void _handleTap(TapDownDetails details, Size previewSize) {
    // Convert tap coordinates to normalized values (0.0-1.0)
    final offset = Offset(
      details.localPosition.dx / previewSize.width,
      details.localPosition.dy / previewSize.height,
    );
    context.read<CameraBloc>().add(TapToFocusEvent(offset));
  }

  void _handleCapture() {
    context.read<CameraBloc>().add(CaptureImageEvent(widget.batchId));
  }

  void _handlePermissionDenied(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Camera Permission Required'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.close, color: Colors.white),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: BlocConsumer<CameraBloc, CameraState>(
        listener: (context, state) {
          if (state is CameraPermissionDenied) {
            _handlePermissionDenied(state.message);
          } else if (state is CameraCaptureSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Image captured successfully!'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 1),
              ),
            );
          } else if (state is CameraCaptureError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Capture failed: ${state.message}'),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is CameraInitializing) {
            return const LoadingIndicator(
              message: 'Initializing camera...',
              color: Colors.white,
            );
          }

          if (state is CameraError) {
            return app_error.ErrorWidget(
              message: state.message,
              onRetry: () {
                context.read<CameraBloc>().add(const InitializeCameraEvent());
              },
            );
          }

          if (state is CameraPermissionDenied) {
            return app_error.ErrorWidget(
              message: state.message,
              onRetry: () {
                context.read<CameraBloc>().add(const InitializeCameraEvent());
              },
            );
          }

          if (state is CameraReady ||
              state is CameraCapturing ||
              state is CameraCaptureSuccess ||
              state is CameraCaptureError) {
            final cameraState = _getCameraReadyState(state);
            if (cameraState == null) return const SizedBox.shrink();

            return _buildCameraView(
              context,
              cameraState,
              state is CameraCapturing,
            );
          }

          return const LoadingIndicator(
            message: 'Loading...',
            color: Colors.white,
          );
        },
      ),
    );
  }

  CameraReady? _getCameraReadyState(CameraState state) {
    if (state is CameraReady) return state;
    if (state is CameraCaptureSuccess) return state.previousState;
    if (state is CameraCaptureError) return state.previousState;
    return null;
  }

  Widget _buildCameraView(
    BuildContext context,
    CameraReady state,
    bool isCapturing,
  ) {
    final size = MediaQuery.of(context).size;
    final controller = state.controller;

    if (!controller.value.isInitialized) {
      return const LoadingIndicator(
        message: 'Preparing camera...',
        color: Colors.white,
      );
    }

    // Calculate full-screen preview size
    final aspectRatio = controller.value.aspectRatio;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Full-screen Camera Preview with gestures
        GestureDetector(
          onScaleStart: (details) => _handleScaleStart(details, state),
          onScaleUpdate: (details) => _handleScaleUpdate(details, state),
          onTapDown: (details) {
            // Use screen size for tap coordinates
            _handleTap(details, size);
          },
          child: SizedBox.expand(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: size.width,
                height: size.width * aspectRatio,
                child: CameraPreview(controller),
              ),
            ),
          ),
        ),

        // Focus indicator overlay (full screen)
        if (state.showFocusIndicator && state.focusPoint != null)
          Positioned(
            left: state.focusPoint!.dx * size.width - 40,
            top: state.focusPoint!.dy * size.height - 40,
            child: FocusIndicatorWidget(
              focusPoint: state.focusPoint,
              visible: state.showFocusIndicator,
              previewSize: size,
            ),
          ),

        // Top gradient overlay for better visibility
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black.withOpacity(0.5), Colors.transparent],
              ),
            ),
          ),
        ),

        // Bottom gradient overlay
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Colors.black.withOpacity(0.7), Colors.transparent],
              ),
            ),
          ),
        ),

        // Zoom preset buttons - iPhone style (bottom center)
        Positioned(
          bottom: 140,
          left: 0,
          right: 0,
          child: Center(
            child: ZoomPresetButtons(
              presets: state.availableZoomLevels,
              currentZoom: state.currentZoomLevel,
              onZoomChanged: (zoom) {
                context.read<CameraBloc>().add(SetZoomEvent(zoom));
              },
            ),
          ),
        ),

        // Capture button - iPhone style (large, centered bottom)
        Positioned(
          bottom: 30,
          left: 0,
          right: 0,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Capture button
              CaptureButton(
                onPressed: _handleCapture,
                isCapturing: isCapturing,
              ),

              // Flip camera button
              // Container(
              //   width: 50,
              //   height: 50,
              //   decoration: BoxDecoration(
              //     color: Colors.black.withOpacity(0.3),
              //     shape: BoxShape.circle,
              //   ),
              //   child: const Icon(
              //     Icons.flip_camera_ios,
              //     color: Colors.white,
              //     size: 28,
              //   ),
              // ),
            ],
          ),
        ),

        // Zoom level indicator - top center
        Positioned(
          top: 100,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${state.currentZoomLevel.toStringAsFixed(1)}x',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),

        // Zoom slider - right side
        Positioned(
          right: 20,
          top: size.height * 0.25,
          bottom: size.height * 0.3,
          child: ZoomSliderWidget(
            currentZoom: state.currentZoomLevel,
            minZoom: state.minZoomLevel,
            maxZoom: state.maxZoomLevel,
            onZoomChanged: (zoom) {
              context.read<CameraBloc>().add(SetZoomEvent(zoom));
            },
          ),
        ),
      ],
    );
  }
}
