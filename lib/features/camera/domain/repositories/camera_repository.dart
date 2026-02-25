import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';

/// Camera value object containing camera metadata
class CameraInfo {
  final CameraController controller;
  final double minZoomLevel;
  final double maxZoomLevel;
  final List<double> availableZoomLevels;

  CameraInfo({
    required this.controller,
    required this.minZoomLevel,
    required this.maxZoomLevel,
    required this.availableZoomLevels,
  });
}

/// Abstract repository for camera operations
abstract class CameraRepository {
  /// Initialize camera and return camera info
  Future<Either<Failure, CameraInfo>> initializeCamera();

  /// Set zoom level
  Future<Either<Failure, Unit>> setZoom(double zoomLevel);

  /// Set focus point (normalized coordinates 0.0-1.0)
  Future<Either<Failure, Unit>> setFocusPoint(Offset offset);

  /// Capture image and return file path
  Future<Either<Failure, String>> captureImage();

  /// Dispose camera resources
  Future<Either<Failure, Unit>> disposeCamera();

  /// Check if camera permission is granted
  Future<Either<Failure, bool>> checkCameraPermission();

  /// Request camera permission
  Future<Either<Failure, bool>> requestCameraPermission();
}
