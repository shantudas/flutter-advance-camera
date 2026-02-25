import 'dart:ui';
import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/exceptions.dart' as app_exceptions;
import '../../../../core/error/failures.dart';
import '../../domain/repositories/camera_repository.dart';
import '../datasources/camera_local_data_source.dart';

/// Implementation of CameraRepository
@LazySingleton(as: CameraRepository)
class CameraRepositoryImpl implements CameraRepository {
  final CameraLocalDataSource dataSource;

  CameraRepositoryImpl(this.dataSource);

  @override
  Future<Either<Failure, CameraInfo>> initializeCamera() async {
    try {
      final controller = await dataSource.initializeCamera();
      final cameraInfo = CameraInfo(
        controller: controller,
        minZoomLevel: dataSource.minZoomLevel,
        maxZoomLevel: dataSource.maxZoomLevel,
        availableZoomLevels: dataSource.availableZoomLevels,
      );
      return Right(cameraInfo);
    } on app_exceptions.PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } on app_exceptions.AppCameraException catch (e) {
      return Left(CameraFailure(e.message));
    } catch (e) {
      return Left(CameraFailure('Unexpected error: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> setZoom(double zoomLevel) async {
    try {
      await dataSource.setZoom(zoomLevel);
      return const Right(unit);
    } on app_exceptions.AppCameraException catch (e) {
      return Left(CameraFailure(e.message));
    } catch (e) {
      return Left(CameraFailure('Failed to set zoom: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> setFocusPoint(Offset offset) async {
    try {
      await dataSource.setFocusPoint(offset);
      return const Right(unit);
    } on app_exceptions.AppCameraException catch (e) {
      return Left(CameraFailure(e.message));
    } catch (e) {
      return Left(CameraFailure('Failed to set focus: $e'));
    }
  }

  @override
  Future<Either<Failure, String>> captureImage() async {
    try {
      final filePath = await dataSource.captureImage();
      return Right(filePath);
    } on app_exceptions.AppCameraException catch (e) {
      return Left(CameraFailure(e.message));
    } on app_exceptions.StorageException catch (e) {
      return Left(StorageFailure(e.message));
    } catch (e) {
      return Left(CameraFailure('Failed to capture image: $e'));
    }
  }

  @override
  Future<Either<Failure, Unit>> disposeCamera() async {
    try {
      await dataSource.disposeCamera();
      return const Right(unit);
    } on app_exceptions.AppCameraException catch (e) {
      return Left(CameraFailure(e.message));
    } catch (e) {
      return Left(CameraFailure('Failed to dispose camera: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> checkCameraPermission() async {
    try {
      final hasPermission = await dataSource.checkCameraPermission();
      return Right(hasPermission);
    } on app_exceptions.PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } catch (e) {
      return Left(PermissionFailure('Failed to check permission: $e'));
    }
  }

  @override
  Future<Either<Failure, bool>> requestCameraPermission() async {
    try {
      final granted = await dataSource.requestCameraPermission();
      return Right(granted);
    } on app_exceptions.PermissionException catch (e) {
      return Left(PermissionFailure(e.message));
    } catch (e) {
      return Left(PermissionFailure('Failed to request permission: $e'));
    }
  }
}
