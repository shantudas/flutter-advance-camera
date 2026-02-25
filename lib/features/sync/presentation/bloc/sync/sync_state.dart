import 'package:equatable/equatable.dart';

/// Base class for SyncBloc states
abstract class SyncState extends Equatable {
  const SyncState();

  @override
  List<Object?> get props => [];
}

/// Initial idle state
class SyncIdle extends SyncState {
  const SyncIdle();
}

/// Sync is in progress
class SyncInProgress extends SyncState {
  final int totalBatches;
  final int completedBatches;
  final String? currentBatchId;
  final int? currentBatchTotalImages;
  final int? currentBatchUploadedImages;

  const SyncInProgress({
    required this.totalBatches,
    required this.completedBatches,
    this.currentBatchId,
    this.currentBatchTotalImages,
    this.currentBatchUploadedImages,
  });

  double get batchProgress {
    if (totalBatches == 0) return 0.0;
    return completedBatches / totalBatches;
  }

  double get imageProgress {
    if (currentBatchTotalImages == null || currentBatchTotalImages == 0) {
      return 0.0;
    }
    return (currentBatchUploadedImages ?? 0) / currentBatchTotalImages!;
  }

  @override
  List<Object?> get props => [
    totalBatches,
    completedBatches,
    currentBatchId,
    currentBatchTotalImages,
    currentBatchUploadedImages,
  ];
}

/// Sync completed successfully
class SyncSuccess extends SyncState {
  final int uploadedCount;
  final DateTime timestamp;

  const SyncSuccess({required this.uploadedCount, required this.timestamp});

  @override
  List<Object?> get props => [uploadedCount, timestamp];
}

/// Sync failed
class SyncFailed extends SyncState {
  final String message;
  final int? failedBatchCount;

  const SyncFailed(this.message, {this.failedBatchCount});

  @override
  List<Object?> get props => [message, failedBatchCount];
}

/// No connectivity available
class SyncNoConnectivity extends SyncState {
  final String message;

  const SyncNoConnectivity(this.message);

  @override
  List<Object?> get props => [message];
}
