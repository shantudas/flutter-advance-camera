import 'dart:ui';
import 'package:equatable/equatable.dart';

/// Base class for all camera events
abstract class CameraEvent extends Equatable {
  const CameraEvent();

  @override
  List<Object?> get props => [];
}

/// Event to initialize the camera
class InitializeCameraEvent extends CameraEvent {
  const InitializeCameraEvent();
}

/// Event to set zoom level
class SetZoomEvent extends CameraEvent {
  final double zoomLevel;

  const SetZoomEvent(this.zoomLevel);

  @override
  List<Object> get props => [zoomLevel];
}

/// Event to set focus point (tap-to-focus)
class TapToFocusEvent extends CameraEvent {
  final Offset offset;

  const TapToFocusEvent(this.offset);

  @override
  List<Object> get props => [offset];
}

/// Event to capture an image
class CaptureImageEvent extends CameraEvent {
  final String batchId;

  const CaptureImageEvent(this.batchId);

  @override
  List<Object> get props => [batchId];
}

/// Event to dispose camera
class DisposeCamera extends CameraEvent {
  const DisposeCamera();
}

/// Event fired when focus indicator timer expires
class FocusIndicatorTimeout extends CameraEvent {
  const FocusIndicatorTimeout();
}
