import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../../domain/entities/batch.dart';
import '../../../domain/usecases/delete_batch.dart';
import '../../../domain/usecases/get_pending_batches.dart';
import '../../../domain/usecases/retry_batch.dart';
import 'batch_event.dart';
import 'batch_state.dart';

/// BLoC for managing batch list and operations
@injectable
class BatchBloc extends Bloc<BatchEvent, BatchState> {
  final GetPendingBatches _getPendingBatches;
  final DeleteBatch _deleteBatch;
  final RetryBatch _retryBatch;

  StreamSubscription? _batchesSubscription;

  BatchBloc(this._getPendingBatches, this._deleteBatch, this._retryBatch)
    : super(const BatchInitial()) {
    on<LoadBatches>(_onLoadBatches);
    on<DeleteBatchEvent>(_onDeleteBatch);
    on<RetryBatchEvent>(_onRetryBatch);
  }

  Future<void> _onLoadBatches(
    LoadBatches event,
    Emitter<BatchState> emit,
  ) async {
    emit(const BatchLoading());

    await _batchesSubscription?.cancel();

    try {
      final result = await _getPendingBatches(NoParams());

      result.fold(
        (failure) {
          emit(BatchError(failure.toString()));
        },
        (batches) {
          final pending = batches
              .where((b) => b.status == BatchStatus.pending)
              .length;
          final uploaded = batches
              .where((b) => b.status == BatchStatus.uploaded)
              .length;
          final failed = batches
              .where(
                (b) =>
                    b.status == BatchStatus.failed ||
                    b.status == BatchStatus.permanentlyFailed,
              )
              .length;

          emit(
            BatchListLoaded(
              batches: batches,
              pendingCount: pending,
              uploadedCount: uploaded,
              failedCount: failed,
            ),
          );
        },
      );
    } catch (e) {
      emit(BatchError('Failed to load batches: ${e.toString()}'));
    }
  }

  Future<void> _onDeleteBatch(
    DeleteBatchEvent event,
    Emitter<BatchState> emit,
  ) async {
    final currentState = state;
    if (currentState is BatchListLoaded) {
      emit(
        BatchOperationInProgress(
          message: 'Deleting batch...',
          currentBatches: currentState.batches,
        ),
      );

      final result = await _deleteBatch(DeleteBatchParams(event.batchId));

      result.fold(
        (failure) => emit(BatchError(failure.toString())),
        (_) => emit(const BatchOperationSuccess('Batch deleted successfully')),
      );
    }
  }

  Future<void> _onRetryBatch(
    RetryBatchEvent event,
    Emitter<BatchState> emit,
  ) async {
    final currentState = state;
    if (currentState is BatchListLoaded) {
      emit(
        BatchOperationInProgress(
          message: 'Retrying batch upload...',
          currentBatches: currentState.batches,
        ),
      );

      final result = await _retryBatch(RetryBatchParams(event.batchId));

      result.fold(
        (failure) => emit(BatchError(failure.toString())),
        (_) => emit(const BatchOperationSuccess('Batch retry initiated')),
      );
    }
  }

  @override
  Future<void> close() {
    _batchesSubscription?.cancel();
    return super.close();
  }
}
