import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/media_metadata.dart';

class ExifLocationSheet extends StatelessWidget {
  final MediaItem item;
  final MediaMetadata? metadata;

  const ExifLocationSheet({
    super.key,
    required this.item,
    this.metadata,
  });

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sizeFormatted = _formatFileSize(item.fileSize);
    final resString = '${item.width} × ${item.height}';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade600,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Detail & Informasi EXIF',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoRow(
              context,
              icon: Icons.calendar_today_rounded,
              title: 'Waktu Pengambilan',
              subtitle:
                  '${DateFormatter.getDayName(item.createdAt)}, ${DateFormatter.getDateFormatted(item.createdAt)} ${DateFormatter.getTimeFormatted(item.createdAt)}',
            ),
            const Divider(height: 24),
            _buildInfoRow(
              context,
              icon: Icons.insert_drive_file_outlined,
              title: 'File & Ukuran',
              subtitle: '${item.fileName}\n$sizeFormatted • $resString • ${item.mimeType}',
            ),
            const Divider(height: 24),
            _buildInfoRow(
              context,
              icon: Icons.camera_alt_outlined,
              title: 'Kamera',
              subtitle: metadata?.cameraMake != null
                  ? '${metadata!.cameraMake} ${metadata!.cameraModel ?? ''}'
                  : 'Kamera Standar / Exif Tidak Tersedia',
            ),
            const Divider(height: 24),
            _buildInfoRow(
              context,
              icon: Icons.location_on_outlined,
              title: 'Lokasi GPS',
              subtitle: metadata != null && metadata!.hasLocation
                  ? metadata!.locationString
                  : 'Lokasi Tidak Tersedia',
            ),
            if (metadata != null && metadata!.hasLocation) ...[
              const SizedBox(height: 12),
              Container(
                height: 120,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.map_rounded, color: Colors.blueAccent, size: 36),
                      const SizedBox(height: 4),
                      Text(
                        'Lat: ${metadata!.latitude!.toStringAsFixed(4)}, Long: ${metadata!.longitude!.toStringAsFixed(4)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
