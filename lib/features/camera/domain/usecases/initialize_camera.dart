import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/camera_repository.dart';

/// Use case for initializing the camera
@lazySingleton
class InitializeCamera implements UseCase<CameraInfo, NoParams> {
  final CameraRepository repository;

  InitializeCamera(this.repository);

  @override
  Future<Either<Failure, CameraInfo>> call(NoParams params) async {
    return await repository.initializeCamera();
  }
}
