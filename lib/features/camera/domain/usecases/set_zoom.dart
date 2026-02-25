import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/camera_repository.dart';

/// Parameters for SetZoom use case
class SetZoomParams extends Equatable {
  final double zoomLevel;

  const SetZoomParams(this.zoomLevel);

  @override
  List<Object> get props => [zoomLevel];
}

/// Use case for setting camera zoom level
@lazySingleton
class SetZoom implements UseCase<Unit, SetZoomParams> {
  final CameraRepository repository;

  SetZoom(this.repository);

  @override
  Future<Either<Failure, Unit>> call(SetZoomParams params) async {
    return await repository.setZoom(params.zoomLevel);
  }
}
