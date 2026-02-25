import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../../domain/usecases/capture_image.dart';
import '../../../domain/usecases/initialize_camera.dart' as use_cases;
import '../../../domain/usecases/set_zoom.dart';
import '../../../domain/usecases/tap_to_focus.dart';
import 'camera_event.dart';
import 'camera_state.dart';

/// BLoC for managing camera state
@injectable
class CameraBloc extends Bloc<CameraEvent, CameraState> {
  final use_cases.InitializeCamera initializeCamera;
  final SetZoom setZoom;
  final TapToFocus tapToFocus;
  final CaptureImage captureImage;

  Timer? _focusIndicatorTimer;

  CameraBloc({
    required this.initializeCamera,
    required this.setZoom,
    required this.tapToFocus,
    required this.captureImage,
  }) : super(const CameraUninitialized()) {
    on<InitializeCameraEvent>(_onInitializeCamera);
    on<SetZoomEvent>(_onSetZoom);
    on<TapToFocusEvent>(_onTapToFocus);
    on<CaptureImageEvent>(_onCaptureImage);
    on<DisposeCamera>(_onDisposeCamera);
    on<FocusIndicatorTimeout>(_onFocusIndicatorTimeout);
  }

  Future<void> _onInitializeCamera(
    InitializeCameraEvent event,
    Emitter<CameraState> emit,
  ) async {
    emit(const CameraInitializing());

    final result = await initializeCamera(NoParams());

    result.fold(
      (failure) {
        if (failure.message.contains('permission')) {
          emit(CameraPermissionDenied(failure.message));
        } else {
          emit(CameraError(failure.message));
        }
      },
      (cameraInfo) {
        emit(
          CameraReady(
            controller: cameraInfo.controller,
            currentZoomLevel: AppConstants.defaultZoom,
            minZoomLevel: cameraInfo.minZoomLevel,
            maxZoomLevel: cameraInfo.maxZoomLevel,
            availableZoomLevels: cameraInfo.availableZoomLevels,
          ),
        );
      },
    );
  }

  Future<void> _onSetZoom(SetZoomEvent event, Emitter<CameraState> emit) async {
    if (state is! CameraReady) return;

    final currentState = state as CameraReady;

    // Clamp zoom within bounds
    final clampedZoom = event.zoomLevel.clamp(
      currentState.minZoomLevel,
      currentState.maxZoomLevel,
    );

    // Update state optimistically
    emit(currentState.copyWith(currentZoomLevel: clampedZoom));

    // Apply zoom to camera
    final result = await setZoom(SetZoomParams(clampedZoom));

    result.fold(
      (failure) {
        // Revert on failure
        emit(currentState);
      },
      (_) {
        // Keep the updated state
      },
    );
  }

  Future<void> _onTapToFocus(
    TapToFocusEvent event,
    Emitter<CameraState> emit,
  ) async {
    if (state is! CameraReady) return;

    final currentState = state as CameraReady;

    // Show focus indicator at tap point
    emit(
      currentState.copyWith(focusPoint: event.offset, showFocusIndicator: true),
    );

    // Apply focus to camera
    final result = await tapToFocus(TapToFocusParams(event.offset));

    // Start timer to hide focus indicator
    _focusIndicatorTimer?.cancel();
    _focusIndicatorTimer = Timer(
      AppConstants.focusIndicatorDuration,
      () => add(const FocusIndicatorTimeout()),
    );

    result.fold(
      (failure) {
        // On failure, still keep the indicator visible
        // It will be hidden by the timer
      },
      (_) {
        // Success - indicator will be hidden by timer
      },
    );
  }

  Future<void> _onCaptureImage(
    CaptureImageEvent event,
    Emitter<CameraState> emit,
  ) async {
    if (state is! CameraReady) return;

    final currentState = state as CameraReady;

    emit(const CameraCapturing());

    final result = await captureImage(CaptureImageParams(event.batchId));

    await result.fold(
      (failure) async {
        emit(CameraCaptureError(failure.message, currentState));
        // Auto-return to ready state after a short delay
        await Future.delayed(const Duration(seconds: 2));
        if (!emit.isDone) {
          emit(currentState);
        }
      },
      (imageRecord) async {
        emit(CameraCaptureSuccess(imageRecord, currentState));
        // Auto-return to ready state after showing success
        await Future.delayed(const Duration(milliseconds: 500));
        if (!emit.isDone) {
          emit(currentState);
        }
      },
    );
  }

  Future<void> _onDisposeCamera(
    DisposeCamera event,
    Emitter<CameraState> emit,
  ) async {
    _focusIndicatorTimer?.cancel();

    if (state is CameraReady) {
      final currentState = state as CameraReady;
      await currentState.controller.dispose();
    }

    emit(const CameraUninitialized());
  }

  void _onFocusIndicatorTimeout(
    FocusIndicatorTimeout event,
    Emitter<CameraState> emit,
  ) {
    if (state is CameraReady) {
      final currentState = state as CameraReady;
      emit(currentState.copyWith(showFocusIndicator: false));
    }
  }

  @override
  Future<void> close() {
    _focusIndicatorTimer?.cancel();
    return super.close();
  }
}
