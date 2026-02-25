import 'dart:ui';
import 'package:camera/camera.dart';
import 'package:equatable/equatable.dart';
import '../../../../sync/domain/entities/image_record.dart';

/// Base class for all camera states
abstract class CameraState extends Equatable {
  const CameraState();

  @override
  List<Object?> get props => [];
}

/// Camera is not yet initialized
class CameraUninitialized extends CameraState {
  const CameraUninitialized();
}

/// Camera is initializing
class CameraInitializing extends CameraState {
  const CameraInitializing();
}

/// Camera is ready and operational
class CameraReady extends CameraState {
  final CameraController controller;
  final double currentZoomLevel;
  final double minZoomLevel;
  final double maxZoomLevel;
  final List<double> availableZoomLevels;
  final Offset? focusPoint;
  final bool showFocusIndicator;

  const CameraReady({
    required this.controller,
    required this.currentZoomLevel,
    required this.minZoomLevel,
    required this.maxZoomLevel,
    required this.availableZoomLevels,
    this.focusPoint,
    this.showFocusIndicator = false,
  });

  CameraReady copyWith({
    CameraController? controller,
    double? currentZoomLevel,
    double? minZoomLevel,
    double? maxZoomLevel,
    List<double>? availableZoomLevels,
    Offset? focusPoint,
    bool? showFocusIndicator,
  }) {
    return CameraReady(
      controller: controller ?? this.controller,
      currentZoomLevel: currentZoomLevel ?? this.currentZoomLevel,
      minZoomLevel: minZoomLevel ?? this.minZoomLevel,
      maxZoomLevel: maxZoomLevel ?? this.maxZoomLevel,
      availableZoomLevels: availableZoomLevels ?? this.availableZoomLevels,
      focusPoint: focusPoint ?? this.focusPoint,
      showFocusIndicator: showFocusIndicator ?? this.showFocusIndicator,
    );
  }

  @override
  List<Object?> get props => [
    controller,
    currentZoomLevel,
    minZoomLevel,
    maxZoomLevel,
    availableZoomLevels,
    focusPoint,
    showFocusIndicator,
  ];
}

/// Camera permission was denied
class CameraPermissionDenied extends CameraState {
  final String message;

  const CameraPermissionDenied(this.message);

  @override
  List<Object> get props => [message];
}

/// Camera encountered an error
class CameraError extends CameraState {
  final String message;

  const CameraError(this.message);

  @override
  List<Object> get props => [message];
}

/// Image capture in progress
class CameraCapturing extends CameraState {
  const CameraCapturing();
}

/// Image captured successfully
class CameraCaptureSuccess extends CameraState {
  final ImageRecord imageRecord;
  final CameraReady previousState;

  const CameraCaptureSuccess(this.imageRecord, this.previousState);

  @override
  List<Object> get props => [imageRecord, previousState];
}

/// Image capture failed
class CameraCaptureError extends CameraState {
  final String message;
  final CameraReady previousState;

  const CameraCaptureError(this.message, this.previousState);

  @override
  List<Object> get props => [message, previousState];
}
