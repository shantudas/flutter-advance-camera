import 'dart:io';
import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart' as app_exceptions;

/// Abstract interface for camera data source
abstract class CameraLocalDataSource {
  Future<CameraController> initializeCamera();
  Future<void> setZoom(double zoomLevel);
  Future<void> setFocusPoint(Offset offset);
  Future<String> captureImage();
  Future<void> disposeCamera();
  Future<bool> checkCameraPermission();
  Future<bool> requestCameraPermission();
  double get minZoomLevel;
  double get maxZoomLevel;
  List<double> get availableZoomLevels;
}

/// Implementation of CameraLocalDataSource
@LazySingleton(as: CameraLocalDataSource)
class CameraLocalDataSourceImpl implements CameraLocalDataSource {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  double _minZoom = AppConstants.minZoom;
  double _maxZoom = AppConstants.maxZoom;
  List<double> _availableZoomLevels = AppConstants.zoomPresets.toList();

  @override
  double get minZoomLevel => _minZoom;

  @override
  double get maxZoomLevel => _maxZoom;

  @override
  List<double> get availableZoomLevels => _availableZoomLevels;

  @override
  Future<bool> checkCameraPermission() async {
    try {
      final status = await Permission.camera.status;
      return status.isGranted;
    } catch (e) {
      throw app_exceptions.PermissionException(
        'Failed to check camera permission: $e',
      );
    }
  }

  @override
  Future<bool> requestCameraPermission() async {
    try {
      final status = await Permission.camera.request();
      return status.isGranted;
    } catch (e) {
      throw app_exceptions.PermissionException(
        'Failed to request camera permission: $e',
      );
    }
  }

  @override
  Future<CameraController> initializeCamera() async {
    try {
      // Check permission first
      final hasPermission = await checkCameraPermission();
      if (!hasPermission) {
        final granted = await requestCameraPermission();
        if (!granted) {
          throw app_exceptions.PermissionException('Camera permission denied');
        }
      }

      // Get available cameras
      _cameras = await availableCameras();
      if (_cameras == null || _cameras!.isEmpty) {
        throw app_exceptions.AppCameraException('No cameras available');
      }

      // Find back camera (prefer wide angle)
      final backCamera = _cameras!.firstWhere(
        (camera) => camera.lensDirection == CameraLensDirection.back,
        orElse: () => _cameras!.first,
      );

      // Initialize controller
      _controller = CameraController(
        backCamera,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _controller!.initialize();

      // Get zoom capabilities
      _minZoom = await _controller!.getMinZoomLevel();
      _maxZoom = await _controller!.getMaxZoomLevel();

      // Calculate available zoom levels based on camera capabilities
      _availableZoomLevels = AppConstants.zoomPresets
          .where((level) => level >= _minZoom && level <= _maxZoom)
          .toList();

      // Set default zoom
      await _controller!.setZoomLevel(AppConstants.defaultZoom);

      return _controller!;
    } catch (e) {
      throw app_exceptions.AppCameraException(
        'Failed to initialize camera: $e',
      );
    }
  }

  @override
  Future<void> setZoom(double zoomLevel) async {
    try {
      if (_controller == null || !_controller!.value.isInitialized) {
        throw app_exceptions.AppCameraException('Camera not initialized');
      }

      // Clamp zoom level within bounds
      final clampedZoom = zoomLevel.clamp(_minZoom, _maxZoom);
      await _controller!.setZoomLevel(clampedZoom);
    } catch (e) {
      throw app_exceptions.AppCameraException('Failed to set zoom: $e');
    }
  }

  @override
  Future<void> setFocusPoint(Offset offset) async {
    try {
      if (_controller == null || !_controller!.value.isInitialized) {
        throw app_exceptions.AppCameraException('Camera not initialized');
      }

      // Clamp offset within valid range
      final clampedOffset = Offset(
        offset.dx.clamp(0.0, 1.0),
        offset.dy.clamp(0.0, 1.0),
      );

      await _controller!.setFocusPoint(clampedOffset);
      await _controller!.setFocusMode(FocusMode.auto);
    } catch (e) {
      // Silently fall back to continuous auto-focus
      try {
        await _controller?.setFocusMode(FocusMode.auto);
      } catch (_) {
        // Ignore if continuous auto-focus also fails
      }
    }
  }

  @override
  Future<String> captureImage() async {
    try {
      if (_controller == null || !_controller!.value.isInitialized) {
        throw app_exceptions.AppCameraException('Camera not initialized');
      }

      // Get app documents directory
      final directory = await getApplicationDocumentsDirectory();
      final imageDir = Directory(
        '${directory.path}/${AppConstants.imageDirectory}',
      );

      // Create directory if it doesn't exist
      if (!await imageDir.exists()) {
        await imageDir.create(recursive: true);
      }

      // Generate filename with timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final filePath =
          '${imageDir.path}/IMG_$timestamp${AppConstants.imageExtension}';

      // Capture image
      final XFile image = await _controller!.takePicture();

      // Move to app directory
      final File savedImage = File(filePath);
      await File(image.path).copy(savedImage.path);

      return filePath;
    } catch (e) {
      throw app_exceptions.AppCameraException('Failed to capture image: $e');
    }
  }

  @override
  Future<void> disposeCamera() async {
    try {
      await _controller?.dispose();
      _controller = null;
    } catch (e) {
      throw app_exceptions.AppCameraException('Failed to dispose camera: $e');
    }
  }
}
