import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/batch.dart';
import '../../domain/entities/image_record.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/di/injection_container.dart';
import '../../domain/repositories/batch_repository.dart';
import '../bloc/sync/sync_bloc.dart';
import '../bloc/sync/sync_state.dart';
import 'sync_status_badge.dart';

/// List item widget for displaying batch information with image thumbnails
class BatchListItem extends StatefulWidget {
  final Batch batch;
  final VoidCallback? onDelete;
  final VoidCallback? onRetry;
  final VoidCallback? onUpload;

  const BatchListItem({
    super.key,
    required this.batch,
    this.onDelete,
    this.onRetry,
    this.onUpload,
  });

  @override
  State<BatchListItem> createState() => _BatchListItemState();
}

class _BatchListItemState extends State<BatchListItem> {
  List<ImageRecord>? _images;
  bool _loadingImages = false;

  @override
  void initState() {
    super.initState();
    _loadImages();
  }

  Future<void> _loadImages() async {
    if (widget.batch.imageIds.isEmpty) return;

    setState(() {
      _loadingImages = true;
    });

    try {
      final repository = getIt<BatchRepository>();
      final result = await repository.getImagesForBatch(widget.batch.id);

      result.fold(
        (failure) {
          // Failed to load images, keep showing placeholders
          if (mounted) {
            setState(() {
              _loadingImages = false;
            });
          }
        },
        (images) {
          if (mounted) {
            setState(() {
              _images = images;
              _loadingImages = false;
            });
          }
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingImages = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final canRetry =
        widget.batch.status == BatchStatus.failed ||
        widget.batch.status == BatchStatus.permanentlyFailed;
    final isPending = widget.batch.status == BatchStatus.pending;
    final isUploaded = widget.batch.status == BatchStatus.uploaded;

    return BlocBuilder<SyncBloc, SyncState>(
      builder: (context, syncState) {
        // Check if this batch is currently being uploaded
        final isCurrentlyUploading =
            syncState is SyncInProgress &&
            syncState.currentBatchId == widget.batch.id;

        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 2,
          child: InkWell(
            onTap: () {
              // TODO: Navigate to batch details
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.batch.name,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              DateFormatter.formatRelativeTime(
                                widget.batch.createdAt,
                              ),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                          ],
                        ),
                      ),
                      SyncStatusBadge(status: widget.batch.status),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.photo_library,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.batch.imageIds.length} ${widget.batch.imageIds.length == 1 ? 'image' : 'images'}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[700],
                        ),
                      ),
                      const Spacer(),
                      if (widget.batch.retryCount > 0)
                        Text(
                          'Retry: ${widget.batch.retryCount}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Colors.orange[700],
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                    ],
                  ),
                  // Image thumbnails with circular progress
                  if (widget.batch.imageIds.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 80,
                      child: _loadingImages
                          ? const Center(child: CircularProgressIndicator())
                          : ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: widget.batch.imageIds.length > 5
                                  ? 5
                                  : widget.batch.imageIds.length,
                              itemBuilder: (context, index) {
                                final hasImageData =
                                    _images != null && index < _images!.length;
                                final imagePath = hasImageData
                                    ? _images![index].filePath
                                    : null;

                                return Padding(
                                  padding: const EdgeInsets.only(right: 8),
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [
                                      Container(
                                        width: 80,
                                        height: 80,
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300],
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                        child:
                                            imagePath != null &&
                                                File(imagePath).existsSync()
                                            ? ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                                child: Image.file(
                                                  File(imagePath),
                                                  fit: BoxFit.cover,
                                                  errorBuilder:
                                                      (
                                                        context,
                                                        error,
                                                        stackTrace,
                                                      ) {
                                                        return Icon(
                                                          Icons.broken_image,
                                                          color:
                                                              Colors.grey[600],
                                                          size: 32,
                                                        );
                                                      },
                                                ),
                                              )
                                            : Icon(
                                                Icons.image,
                                                color: Colors.grey[600],
                                                size: 32,
                                              ),
                                      ),
                                      // Circular progress overlay for uploading images
                                      if (isCurrentlyUploading &&
                                          syncState
                                                  .currentBatchUploadedImages !=
                                              null)
                                        Container(
                                          width: 80,
                                          height: 80,
                                          decoration: BoxDecoration(
                                            color: Colors.black.withOpacity(
                                              0.5,
                                            ),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Center(
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                SizedBox(
                                                  width: 30,
                                                  height: 30,
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 3,
                                                    value:
                                                        index <
                                                            syncState
                                                                .currentBatchUploadedImages!
                                                        ? 1.0
                                                        : (index ==
                                                                  syncState
                                                                      .currentBatchUploadedImages!
                                                              ? 0.5
                                                              : 0.0),
                                                    backgroundColor:
                                                        Colors.white30,
                                                    valueColor:
                                                        const AlwaysStoppedAnimation<
                                                          Color
                                                        >(Colors.white),
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                if (index ==
                                                    syncState
                                                        .currentBatchUploadedImages!)
                                                  const Icon(
                                                    Icons.upload,
                                                    size: 12,
                                                    color: Colors.white,
                                                  ),
                                                if (index <
                                                    syncState
                                                        .currentBatchUploadedImages!)
                                                  const Icon(
                                                    Icons.check,
                                                    size: 12,
                                                    color: Colors.white,
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    if (widget.batch.imageIds.length > 5)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          '+${widget.batch.imageIds.length - 5} more',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.grey[600]),
                        ),
                      ),
                  ],
                  // Horizontal progress bar for batch upload
                  if (isCurrentlyUploading) ...[
                    const SizedBox(height: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Uploading batch...',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Colors.blue[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                            ),
                            Text(
                              '${(syncState.imageProgress * 100).toInt()}%',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: Colors.blue[700],
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: syncState.imageProgress,
                          backgroundColor: Colors.grey[300],
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.blue[600]!,
                          ),
                        ),
                        if (syncState.currentBatchUploadedImages != null &&
                            syncState.currentBatchTotalImages != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '${syncState.currentBatchUploadedImages} of ${syncState.currentBatchTotalImages} images uploaded',
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(color: Colors.grey[600]),
                            ),
                          ),
                      ],
                    ),
                  ],
                  if (canRetry || isPending || !isUploaded) ...[
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (isPending && !isCurrentlyUploading)
                          ElevatedButton.icon(
                            onPressed: widget.onUpload,
                            icon: const Icon(Icons.cloud_upload, size: 18),
                            label: const Text('Upload'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue[600],
                              foregroundColor: Colors.white,
                            ),
                          ),
                        if (canRetry) ...[
                          if (isPending) const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: widget.onRetry,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('Retry'),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.orange[700],
                            ),
                          ),
                        ],
                        const SizedBox(width: 8),
                        TextButton.icon(
                          onPressed: widget.onDelete,
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: const Text('Delete'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.red[700],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
