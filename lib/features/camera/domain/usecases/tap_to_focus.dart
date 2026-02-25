import 'dart:ui';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:injectable/injectable.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/camera_repository.dart';

/// Parameters for TapToFocus use case
class TapToFocusParams extends Equatable {
  final Offset offset;

  const TapToFocusParams(this.offset);

  @override
  List<Object> get props => [offset];
}

/// Use case for setting focus point via tap
@lazySingleton
class TapToFocus implements UseCase<Unit, TapToFocusParams> {
  final CameraRepository repository;

  TapToFocus(this.repository);

  @override
  Future<Either<Failure, Unit>> call(TapToFocusParams params) async {
    return await repository.setFocusPoint(params.offset);
  }
}
