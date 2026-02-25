import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../../core/services/workmanager_service.dart';
import '../../../../../core/usecases/usecase.dart';
import '../../../domain/usecases/get_pending_batches.dart';
import '../../../domain/usecases/retry_batch.dart';
import '../../../domain/usecases/trigger_sync.dart' as usecases;
import 'sync_event.dart';
import 'sync_state.dart';

/// BLoC for managing sync operations and connectivity
@injectable
class SyncBloc extends Bloc<SyncEvent, SyncState> {
  final usecases.TriggerSync _triggerSync;
  final RetryBatch _retryBatch;
  final GetPendingBatches _getPendingBatches;
  final Connectivity _connectivity;

  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  SyncBloc(
    this._triggerSync,
    this._retryBatch,
    this._getPendingBatches,
    this._connectivity,
  ) : super(const SyncIdle()) {
    on<TriggerSync>(_onTriggerSync);
    on<ConnectivityChanged>(_onConnectivityChanged);
    on<RetryBatchEvent>(_onRetryBatch);
    on<WorkerCallbackReceived>(_onWorkerCallback);

    // Subscribe to connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
      results,
    ) {
      final isConnected =
          results.isNotEmpty &&
          results.any((result) => result != ConnectivityResult.none);
      add(ConnectivityChanged(isConnected));
    });
  }

  /// Handle TriggerSync event
  Future<void> _onTriggerSync(
    TriggerSync event,
    Emitter<SyncState> emit,
  ) async {
    try {
      // First get pending batches to know total count
      final batchesResult = await _getPendingBatches(NoParams());

      await batchesResult.fold(
        (failure) async {
          emit(SyncFailed(failure.message));
          await Future.delayed(const Duration(seconds: 2));
          if (!emit.isDone) {
            emit(const SyncIdle());
          }
        },
        (batches) async {
          final totalBatches = batches.length;

          if (totalBatches == 0) {
            emit(const SyncIdle());
            return;
          }

          emit(SyncInProgress(totalBatches: totalBatches, completedBatches: 0));

          // Track progress for each batch
          int completed = 0;
          for (final batch in batches) {
            emit(
              SyncInProgress(
                totalBatches: totalBatches,
                completedBatches: completed,
                currentBatchId: batch.id,
                currentBatchTotalImages: batch.imageIds.length,
                currentBatchUploadedImages: 0,
              ),
            );

            // Simulate image-by-image progress (since we don't have real-time updates)
            // In reality, this would need to be updated by the upload data source
            for (int i = 0; i <= batch.imageIds.length; i++) {
              emit(
                SyncInProgress(
                  totalBatches: totalBatches,
                  completedBatches: completed,
                  currentBatchId: batch.id,
                  currentBatchTotalImages: batch.imageIds.length,
                  currentBatchUploadedImages: i,
                ),
              );

              if (i < batch.imageIds.length) {
                // Small delay to show progress (adjust based on actual upload time)
                await Future.delayed(const Duration(milliseconds: 100));
              }
            }

            completed++;
          }

          final result = await _triggerSync(NoParams());

          await result.fold(
            (failure) async {
              if (failure.message.contains('No network')) {
                emit(SyncNoConnectivity(failure.message));
              } else {
                emit(SyncFailed(failure.message));
              }
              await Future.delayed(const Duration(seconds: 2));
              if (!emit.isDone) {
                emit(const SyncIdle());
              }
            },
            (unit) async {
              emit(
                SyncSuccess(
                  uploadedCount: totalBatches,
                  timestamp: DateTime.now(),
                ),
              );
              await Future.delayed(const Duration(seconds: 2));
              if (!emit.isDone) {
                emit(const SyncIdle());
              }
            },
          );
        },
      );
    } catch (e) {
      emit(SyncFailed('Sync error: $e'));
      await Future.delayed(const Duration(seconds: 2));
      if (!emit.isDone) {
        emit(const SyncIdle());
      }
    }
  }

  /// Handle ConnectivityChanged event
  Future<void> _onConnectivityChanged(
    ConnectivityChanged event,
    Emitter<SyncState> emit,
  ) async {
    if (event.isConnected) {
      // Connectivity restored - do NOT trigger auto-sync
      // Sync should only be triggered manually via UI buttons

      // Schedule a WorkManager one-off task as backup for background sync
      try {
        await WorkManagerService.registerOneOffSync();
      } catch (e) {
        // Silently handle WorkManager registration failures
      }
    } else {
      // No connectivity
      if (state is! SyncIdle) {
        emit(const SyncNoConnectivity('No internet connection'));
        await Future.delayed(const Duration(seconds: 2));
        if (!emit.isDone) {
          emit(const SyncIdle());
        }
      }
    }
  }

  /// Handle RetryBatchEvent
  Future<void> _onRetryBatch(
    RetryBatchEvent event,
    Emitter<SyncState> emit,
  ) async {
    try {
      // Get the batch details to show proper progress
      final batchesResult = await _getPendingBatches(NoParams());

      await batchesResult.fold(
        (failure) async {
          // Continue with basic progress
          emit(
            SyncInProgress(
              totalBatches: 1,
              completedBatches: 0,
              currentBatchId: event.batchId,
            ),
          );
        },
        (batches) async {
          final batch = batches.where((b) => b.id == event.batchId).firstOrNull;
          final imageCount = batch?.imageIds.length ?? 0;

          // Simulate image-by-image progress
          if (imageCount > 0) {
            for (int i = 0; i <= imageCount; i++) {
              emit(
                SyncInProgress(
                  totalBatches: 1,
                  completedBatches: 0,
                  currentBatchId: event.batchId,
                  currentBatchTotalImages: imageCount,
                  currentBatchUploadedImages: i,
                ),
              );

              if (i < imageCount) {
                await Future.delayed(const Duration(milliseconds: 100));
              }
            }
          } else {
            emit(
              SyncInProgress(
                totalBatches: 1,
                completedBatches: 0,
                currentBatchId: event.batchId,
              ),
            );
          }
        },
      );

      final result = await _retryBatch(RetryBatchParams(event.batchId));

      await result.fold(
        (failure) async {
          if (failure.message.contains('No network')) {
            emit(SyncNoConnectivity(failure.message));
          } else {
            emit(SyncFailed(failure.message, failedBatchCount: 1));
          }
          await Future.delayed(const Duration(seconds: 2));
          if (!emit.isDone) {
            emit(const SyncIdle());
          }
        },
        (unit) async {
          emit(SyncSuccess(uploadedCount: 1, timestamp: DateTime.now()));
          await Future.delayed(const Duration(seconds: 2));
          if (!emit.isDone) {
            emit(const SyncIdle());
          }
        },
      );
    } catch (e) {
      emit(SyncFailed('Retry error: $e', failedBatchCount: 1));
      await Future.delayed(const Duration(seconds: 2));
      if (!emit.isDone) {
        emit(const SyncIdle());
      }
    }
  }

  /// Handle WorkerCallbackReceived event (for future WorkManager integration)
  Future<void> _onWorkerCallback(
    WorkerCallbackReceived event,
    Emitter<SyncState> emit,
  ) async {
    // Future implementation: Handle background worker results
    // The Hive stream will automatically update the UI via BatchBloc
    // This event is for showing user-facing feedback about background sync

    if (event.success) {
      emit(
        SyncSuccess(
          uploadedCount: 0, // Unknown count from background
          timestamp: DateTime.now(),
        ),
      );
    } else {
      emit(const SyncFailed('Background sync failed'));
    }

    await Future.delayed(const Duration(seconds: 2));
    if (!emit.isDone) {
      emit(const SyncIdle());
    }
  }

  @override
  Future<void> close() {
    _connectivitySubscription?.cancel();
    return super.close();
  }
}
