import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../bloc/batch/batch_bloc.dart';
import '../bloc/batch/batch_event.dart' as batch_events;
import '../bloc/batch/batch_state.dart';
import '../bloc/sync/sync_bloc.dart';
import '../bloc/sync/sync_event.dart';
import '../bloc/sync/sync_state.dart';
import '../widgets/batch_list_item.dart';
import '../widgets/loading_indicator.dart';
import '../widgets/error_widget.dart' as app_error;

/// Screen displaying pending batch uploads with management options
class PendingUploadsScreen extends StatelessWidget {
  const PendingUploadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              getIt<BatchBloc>()..add(const batch_events.LoadBatches()),
        ),
        BlocProvider(create: (_) => getIt<SyncBloc>()),
      ],
      child: const _PendingUploadsView(),
    );
  }
}

class _PendingUploadsView extends StatelessWidget {
  const _PendingUploadsView();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pending Uploads'),
        elevation: 0,
        actions: [
          BlocBuilder<SyncBloc, SyncState>(
            builder: (context, syncState) {
              if (syncState is SyncInProgress) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            value: syncState.batchProgress,
                            backgroundColor: Colors.white30,
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${(syncState.batchProgress * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return IconButton(
                icon: const Icon(Icons.cloud_upload),
                onPressed: () => _confirmUploadAll(context),
                tooltip: 'Upload All Pending Batches',
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<BatchBloc>().add(const batch_events.LoadBatches());
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: MultiBlocListener(
        listeners: [
          BlocListener<BatchBloc, BatchState>(
            listener: (context, state) {
              if (state is BatchOperationSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 2),
                  ),
                );
                // Reload batches after successful operation
                context.read<BatchBloc>().add(const batch_events.LoadBatches());
              } else if (state is BatchError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.red,
                    duration: const Duration(seconds: 3),
                  ),
                );
              }
            },
          ),
          BlocListener<SyncBloc, SyncState>(
            listener: (context, state) {
              if (state is SyncSuccess) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Upload completed! ${state.uploadedCount} batch(es) uploaded',
                    ),
                    backgroundColor: Colors.green,
                    duration: const Duration(seconds: 2),
                  ),
                );
                // Reload batches to show updated status
                context.read<BatchBloc>().add(const batch_events.LoadBatches());
              } else if (state is SyncFailed) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Upload failed: ${state.message}'),
                    backgroundColor: Colors.red,
                    duration: const Duration(seconds: 3),
                    action: SnackBarAction(
                      label: 'Retry',
                      onPressed: () {
                        context.read<SyncBloc>().add(const TriggerSync());
                      },
                    ),
                  ),
                );
              } else if (state is SyncNoConnectivity) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Colors.orange,
                    duration: const Duration(seconds: 2),
                  ),
                );
              }
            },
          ),
        ],
        child: BlocBuilder<BatchBloc, BatchState>(
          builder: (context, batchState) {
            return _buildBatchContent(context, batchState);
          },
        ),
      ),
    );
  }

  Widget _buildBatchContent(BuildContext context, BatchState state) {
    if (state is BatchLoading) {
      return const LoadingIndicator(message: 'Loading batches...');
    }

    if (state is BatchError) {
      return app_error.ErrorWidget(
        message: state.message,
        onRetry: () {
          context.read<BatchBloc>().add(const batch_events.LoadBatches());
        },
      );
    }

    if (state is BatchListLoaded) {
      return _buildBatchList(context, state);
    }

    if (state is BatchOperationInProgress) {
      return Stack(
        children: [
          _buildBatchListFromBatches(context, state.currentBatches),
          Container(
            color: Colors.black.withOpacity(0.3),
            child: Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(state.message),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    return const Center(child: Text('No batches available'));
  }

  Widget _buildBatchList(BuildContext context, BatchListLoaded state) {
    return Column(
      children: [
        _buildStatistics(context, state),
        Expanded(child: _buildBatchListFromBatches(context, state.batches)),
      ],
    );
  }

  Widget _buildStatistics(BuildContext context, BatchListLoaded state) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).primaryColor.withOpacity(0.1),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            context,
            'Pending',
            state.pendingCount,
            Icons.schedule,
            Colors.orange,
          ),
          _buildStatItem(
            context,
            'Uploaded',
            state.uploadedCount,
            Icons.check_circle,
            Colors.green,
          ),
          _buildStatItem(
            context,
            'Failed',
            state.failedCount,
            Icons.error,
            Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    int count,
    IconData icon,
    Color color,
  ) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 4),
            Text(
              count.toString(),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }

  Widget _buildBatchListFromBatches(BuildContext context, List batches) {
    if (batches.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.photo_library_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No batches yet',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a new batch to get started',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () async {
        context.read<BatchBloc>().add(const batch_events.LoadBatches());
        await Future.delayed(const Duration(milliseconds: 500));
      },
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: batches.length,
        itemBuilder: (context, index) {
          final batch = batches[index];
          return BatchListItem(
            batch: batch,
            onDelete: () => _confirmDelete(context, batch.id),
            onRetry: () => _confirmRetry(context, batch.id),
            onUpload: () => _confirmUpload(context, batch.id),
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, String batchId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Batch'),
        content: const Text(
          'Are you sure you want to delete this batch? '
          'All images in this batch will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      context.read<BatchBloc>().add(batch_events.DeleteBatchEvent(batchId));
    }
  }

  Future<void> _confirmRetry(BuildContext context, String batchId) async {
    // Check if batch is permanently failed
    final batchState = context.read<BatchBloc>().state;
    bool isPermanentlyFailed = false;

    if (batchState is BatchListLoaded) {
      final batch = batchState.batches.firstWhere(
        (b) => b.id == batchId,
        orElse: () => batchState.batches.first,
      );
      isPermanentlyFailed = batch.status.name == 'permanentlyFailed';
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Retry Upload'),
        content: Text(
          isPermanentlyFailed
              ? 'This batch has permanently failed after multiple retries. '
                    'Do you want to manually override and retry again?'
              : 'Do you want to retry uploading this batch?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(
              backgroundColor: isPermanentlyFailed ? Colors.orange : null,
            ),
            child: Text(isPermanentlyFailed ? 'Force Retry' : 'Retry'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      // Use SyncBloc for retry to handle connectivity and backoff
      context.read<SyncBloc>().add(RetryBatchEvent(batchId));
    }
  }

  Future<void> _confirmUpload(BuildContext context, String batchId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Upload Batch'),
        content: const Text('Do you want to upload this batch now?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[600]),
            child: const Text('Upload'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      // Use SyncBloc to upload single batch
      context.read<SyncBloc>().add(RetryBatchEvent(batchId));
    }
  }

  Future<void> _confirmUploadAll(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Upload All Batches'),
        content: const Text('Do you want to upload all pending batches now?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue[600]),
            child: const Text('Upload All'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      // Use SyncBloc to upload all pending batches
      context.read<SyncBloc>().add(const TriggerSync());
    }
  }
}
