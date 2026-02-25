import 'package:equatable/equatable.dart';

/// Base class for SyncBloc events
abstract class SyncEvent extends Equatable {
  const SyncEvent();

  @override
  List<Object?> get props => [];
}

/// Event to trigger manual sync
class TriggerSync extends SyncEvent {
  const TriggerSync();
}

/// Event dispatched when connectivity status changes
class ConnectivityChanged extends SyncEvent {
  final bool isConnected;

  const ConnectivityChanged(this.isConnected);

  @override
  List<Object?> get props => [isConnected];
}

/// Event to retry a specific batch
class RetryBatchEvent extends SyncEvent {
  final String batchId;

  const RetryBatchEvent(this.batchId);

  @override
  List<Object?> get props => [batchId];
}

/// Event dispatched when WorkManager callback is received (for future implementation)
class WorkerCallbackReceived extends SyncEvent {
  final String workerId;
  final bool success;

  const WorkerCallbackReceived(this.workerId, this.success);

  @override
  List<Object?> get props => [workerId, success];
}
