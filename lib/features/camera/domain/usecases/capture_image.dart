import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/camera_repository.dart';
import '../../../sync/domain/repositories/batch_repository.dart';
import '../../../sync/domain/entities/image_record.dart';
import 'package:uuid/uuid.dart';

/// Parameters for CaptureImage use case
class CaptureImageParams extends Equatable {
  final String batchId;

  const CaptureImageParams(this.batchId);

  @override
  List<Object> get props => [batchId];
}

/// Use case for capturing an image and saving it to a batch
@lazySingleton
class CaptureImage implements UseCase<ImageRecord, CaptureImageParams> {
  final CameraRepository cameraRepository;
  final BatchRepository batchRepository;
  final Uuid uuid;

  CaptureImage(this.cameraRepository, this.batchRepository, this.uuid);

  @override
  Future<Either<Failure, ImageRecord>> call(CaptureImageParams params) async {
    // Capture image
    final captureResult = await cameraRepository.captureImage();

    return captureResult.fold((failure) => Left(failure), (filePath) async {
      // Create image record
      final imageRecord = ImageRecord(
        id: uuid.v4(),
        filePath: filePath,
        timestamp: DateTime.now(),
        batchId: params.batchId,
      );

      // Add image to batch
      final addResult = await batchRepository.addImageToBatch(
        params.batchId,
        imageRecord,
      );

      return addResult.fold(
        (failure) => Left(failure),
        (_) => Right(imageRecord),
      );
    });
  }
}
