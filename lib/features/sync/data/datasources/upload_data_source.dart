import 'package:dartz/dartz.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/batch.dart';

/// Abstract interface for upload data source (stubbed API)
abstract class UploadDataSource {
  Future<Either<Failure, Unit>> uploadBatch(Batch batch);
}

/// Mock implementation of UploadDataSource (stubbed API)
@LazySingleton(as: UploadDataSource)
class MockUploadDataSource implements UploadDataSource {
  @override
  Future<Either<Failure, Unit>> uploadBatch(Batch batch) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    // Simulate random success/failure for testing
    // In production, this would be replaced with actual API call

    // For now, always return success
    return const Right(unit);

    // Uncomment below to simulate failures occasionally:
    // final random = Random();
    // if (random.nextBool()) {
    //   return const Left(ServerFailure('Upload failed'));
    // }
    // return const Right(unit);
  }
}
