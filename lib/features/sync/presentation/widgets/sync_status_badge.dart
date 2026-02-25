import 'package:flutter/material.dart';
import '../../domain/entities/batch.dart';
import '../../../../config/theme/app_colors.dart';

/// Status badge widget for batch sync status
class SyncStatusBadge extends StatelessWidget {
  final BatchStatus status;
  final bool compact;

  const SyncStatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final statusInfo = _getStatusInfo(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 12,
        vertical: compact ? 4 : 6,
      ),
      decoration: BoxDecoration(
        color: statusInfo['color'] as Color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusInfo['icon'] as IconData,
            size: compact ? 12 : 16,
            color: Colors.white,
          ),
          SizedBox(width: compact ? 4 : 6),
          Text(
            statusInfo['label'] as String,
            style: TextStyle(
              color: Colors.white,
              fontSize: compact ? 11 : 13,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Map<String, dynamic> _getStatusInfo(BatchStatus status) {
    switch (status) {
      case BatchStatus.pending:
        return {
          'label': 'Pending',
          'icon': Icons.schedule,
          'color': AppColors.pendingColor,
        };
      case BatchStatus.uploading:
        return {
          'label': 'Uploading',
          'icon': Icons.cloud_upload,
          'color': AppColors.uploadingColor,
        };
      case BatchStatus.uploaded:
        return {
          'label': 'Uploaded',
          'icon': Icons.check_circle,
          'color': AppColors.uploadedColor,
        };
      case BatchStatus.failed:
        return {
          'label': 'Failed',
          'icon': Icons.error,
          'color': AppColors.failedColor,
        };
      case BatchStatus.permanentlyFailed:
        return {
          'label': 'Permanently Failed',
          'icon': Icons.cancel,
          'color': Colors.red.shade900,
        };
    }
  }
}
