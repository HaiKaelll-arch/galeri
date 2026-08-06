import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/design_tokens.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/thumbnail_generator.dart';
import '../../../../shared/widgets/widgets.dart';
import '../../domain/entities/media_item.dart';
import '../../domain/entities/media_metadata.dart';
import '../../../albums/data/album_repository.dart';
import '../../../albums/domain/album_categorizer.dart';
import '../bloc/media_event.dart';
import '../bloc/media_bloc.dart';

/// UploadBottomSheet: Cross-platform adaptive media upload interface.
class UploadBottomSheet extends StatefulWidget {
  const UploadBottomSheet({super.key});

  @override
  State<UploadBottomSheet> createState() => _UploadBottomSheetState();
}

class _UploadBottomSheetState extends State<UploadBottomSheet> {
  bool _isProcessing = false;

  final TextEditingController _descController = TextEditingController();
  // Location stored after meta sheet confirms
  Position? _capturedPosition;
  String? _capturedAddress;
  String? _capturedCity;
  String? _capturedProvince;

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  // ─── Mobile: Camera Photo ─────────────────────────────────────────────────
  Future<void> _pickCameraPhoto() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickImage(source: ImageSource.camera);
    if (file != null && mounted) {
      await _showMetaDialogThenSave([file.path], [file.name]);
    }
  }

  // ─── Mobile: Camera Video ─────────────────────────────────────────────────
  Future<void> _pickCameraVideo() async {
    final picker = ImagePicker();
    final XFile? file = await picker.pickVideo(source: ImageSource.camera);
    if (file != null && mounted) {
      await _showMetaDialogThenSave([file.path], [file.name]);
    }
  }

  // ─── Mobile: Gallery ──────────────────────────────────────────────────────
  Future<void> _pickGalleryMedia() async {
    final picker = ImagePicker();
    final List<XFile> files = await picker.pickMultiImage();
    if (files.isNotEmpty && mounted) {
      await _showMetaDialogThenSave(
        files.map((f) => f.path).toList(),
        files.map((f) => f.name).toList(),
      );
    }
  }

  // ─── Desktop: File Picker ────────────────────────────────────────────────
  Future<void> _pickDesktopFiles() async {
    final result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png', 'webp', 'heic', 'gif', 'mp4', 'mov', 'mkv', 'avi'],
      allowMultiple: true,
    );
    if (result != null && result.files.isNotEmpty && mounted) {
      final paths = result.files.where((f) => f.path != null).map((f) => f.path!).toList();
      final names = result.files.map((f) => f.name).toList();
      await _showMetaDialogThenSave(paths, names);
    }
  }

  // ─── Desktop: Folder Picker ──────────────────────────────────────────────
  Future<void> _pickDesktopFolder() async {
    final String? dir = await FilePicker.getDirectoryPath();
    if (dir != null && mounted) {
      final d = Directory(dir);
      final List<String> paths = [];
      final List<String> names = [];
      const exts = {'.jpg', '.jpeg', '.png', '.webp', '.heic', '.gif', '.mp4', '.mov', '.mkv', '.avi'};
      await for (final e in d.list(recursive: false)) {
        if (e is File) {
          final ext = e.path.substring(e.path.lastIndexOf('.')).toLowerCase();
          if (exts.contains(ext)) {
            paths.add(e.path);
            names.add(e.path.split(Platform.pathSeparator).last);
          }
        }
      }
      if (paths.isNotEmpty && mounted) {
        await _showMetaDialogThenSave(paths, names);
      } else if (mounted) {
        GaleriSnackbar.show(context, 'Tidak ditemukan file foto/video di folder tersebut.');
      }
    }
  }

  // ─── Web: File Picker ────────────────────────────────────────────────────
  Future<void> _pickWebFiles() async {
    final result = await FilePicker.pickFiles(type: FileType.media, allowMultiple: true);
    if (result != null && result.files.isNotEmpty && mounted) {
      final paths = result.files.map((f) => f.name).toList();
      final names = result.files.map((f) => f.name).toList();
      await _showMetaDialogThenSave(paths, names);
    }
  }

  // ─── Open meta sheet, then save ─────────────────────────────────────────
  Future<void> _showMetaDialogThenSave(List<String> paths, List<String> names) async {
    _descController.clear();

    final result = await showModalBottomSheet<_MetaResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _MetaInputSheet(
        descController: _descController,
        fileCount: paths.length,
      ),
    );

    if (result != null && mounted) {
      _capturedPosition = result.position;
      _capturedAddress = result.address;
      _capturedCity = result.city;
      _capturedProvince = result.province;
      await _processAndSaveFiles(paths, names);
    }
  }

  // ─── Core save logic ────────────────────────────────────────────────────
  Future<void> _processAndSaveFiles(List<String> paths, List<String> names) async {
    setState(() => _isProcessing = true);
    final bloc = context.read<MediaBloc>();
    final albumRepo = AlbumRepository();
    final customAlbums = await albumRepo.getAlbums();
    
    int successCount = 0;
    final description = _descController.text.trim();

    for (var i = 0; i < paths.length; i++) {
      final filePath = paths[i];
      final fileName = names[i];
      final now = DateTime.now();
      final id = 'media_${now.millisecondsSinceEpoch}_$i';

      final ext = fileName.contains('.') ? fileName.substring(fileName.lastIndexOf('.')).toLowerCase() : '';
      final isVideo = ['.mp4', '.mov', '.mkv', '.avi'].contains(ext);

      int size = 1024 * 500;
      if (!kIsWeb) {
        try { size = await File(filePath).length(); } catch (_) {}
      }

      final dims = await ThumbnailGenerator.getImageDimensions(filePath);
      final thumbPath = await ThumbnailGenerator.generateThumbnail(filePath, id);

      int videoDuration = 0;
      if (isVideo && !kIsWeb) {
        try {
          final vCtrl = VideoPlayerController.file(File(filePath));
          await vCtrl.initialize();
          videoDuration = vCtrl.value.duration.inMilliseconds;
          await vCtrl.dispose();
        } catch (_) {}
      }

      final item = MediaItem(
        id: id,
        filePath: filePath,
        thumbnailPath: thumbPath,
        fileName: fileName,
        mediaType: isVideo ? MediaType.video : MediaType.photo,
        mimeType: isVideo ? 'video/mp4' : 'image/jpeg',
        fileSize: size,
        duration: videoDuration,
        width: dims['width'] ?? 1920,
        height: dims['height'] ?? 1080,
        createdAt: now,
        updatedAt: now,
        description: description,
      );

      final metadata = MediaMetadata(
        mediaId: id,
        dayName: DateFormatter.getDayName(now),
        dateFormatted: DateFormatter.getDateFormatted(now),
        timeFormatted: DateFormatter.getTimeFormatted(now),
        latitude: _capturedPosition?.latitude,
        longitude: _capturedPosition?.longitude,
        address: _capturedAddress,
        city: _capturedCity,
        province: _capturedProvince,
        cameraMake: 'Perangkat Lokal',
        cameraModel: kIsWeb ? 'Web Browser' : Platform.operatingSystem,
      );

      bloc.add(AddMediaItemEvent(item, metadata));

      // Auto-categorize into custom albums if keyword matches
      for (final album in customAlbums) {
        if (AlbumCategorizer.matchesAlbum(album.name, fileName, description)) {
          await albumRepo.addMediaToAlbum(album.id, [id]);
        }
      }

      successCount++;
    }

    if (mounted) {
      setState(() => _isProcessing = false);
      Navigator.pop(context);
      GaleriSnackbar.success(context, '$successCount media berhasil disimpan permanen ke database SQLite!');
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;
    final isMobile = !kIsWeb && (Platform.isAndroid || Platform.isIOS);
    final isDesktop = !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLow,
        borderRadius: AppRadius.topOnly(AppRadius.xxl),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.4),
                  borderRadius: AppRadius.xsBR,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: cs.primaryContainer, borderRadius: AppRadius.mdBR),
                  child: Icon(Icons.cloud_upload_rounded, color: cs.onPrimaryContainer, size: 24),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Unggah & Simpan Media', style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text(
                      isMobile ? 'Android / iOS Mode' : (isDesktop ? 'Desktop Platform Mode' : 'Web Browser Mode'),
                      style: tt.bodySmall?.copyWith(color: cs.primary),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Divider(height: 1),
            const SizedBox(height: 12),

            if (_isProcessing) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Column(children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Memproses metadata EXIF & menyimpan ke SQLite...'),
                  ]),
                ),
              ),
            ] else ...[
              // Mobile
              if (isMobile) ...[
                ListTile(
                  leading: CircleAvatar(backgroundColor: cs.primaryContainer, child: Icon(Icons.camera_alt_rounded, color: cs.primary)),
                  title: const Text('Kamera (Foto)'),
                  subtitle: const Text('Ambil foto baru menggunakan kamera HP'),
                  onTap: _pickCameraPhoto,
                ),
                ListTile(
                  leading: CircleAvatar(backgroundColor: cs.tertiaryContainer, child: Icon(Icons.videocam_rounded, color: cs.tertiary)),
                  title: const Text('Kamera (Video)'),
                  subtitle: const Text('Rekam video baru menggunakan kamera HP'),
                  onTap: _pickCameraVideo,
                ),
                ListTile(
                  leading: CircleAvatar(backgroundColor: cs.secondaryContainer, child: Icon(Icons.photo_library_rounded, color: cs.secondary)),
                  title: const Text('Galeri HP (Multi-select)'),
                  subtitle: const Text('Pilih beberapa foto & video sekaligus'),
                  onTap: _pickGalleryMedia,
                ),
              ],
              // Desktop
              if (isDesktop) ...[
                ListTile(
                  leading: CircleAvatar(backgroundColor: cs.primaryContainer, child: Icon(Icons.insert_drive_file_rounded, color: cs.primary)),
                  title: const Text('File Picker (Multi-file)'),
                  subtitle: const Text('Pilih satu atau beberapa berkas foto & video'),
                  onTap: _pickDesktopFiles,
                ),
                const SizedBox(height: 4),
                ListTile(
                  leading: CircleAvatar(backgroundColor: cs.secondaryContainer, child: Icon(Icons.folder_copy_rounded, color: cs.secondary)),
                  title: const Text('Folder Picker'),
                  subtitle: const Text('Impor seluruh media dari sebuah folder sekaligus'),
                  onTap: _pickDesktopFolder,
                ),
              ],
              // Web
              if (kIsWeb) ...[
                GestureDetector(
                  onTap: _pickWebFiles,
                  child: Container(
                    padding: const EdgeInsets.all(28),
                    decoration: BoxDecoration(
                      color: cs.surfaceContainerHighest,
                      borderRadius: AppRadius.lgBR,
                      border: Border.all(color: cs.primary, width: 2),
                    ),
                    child: Center(
                      child: Column(children: [
                        Icon(Icons.drag_handle_rounded, size: 40, color: cs.primary),
                        const SizedBox(height: 12),
                        Text('Seret & Lepas Berkas Di Sini (Drag & Drop)',
                            style: tt.titleMedium?.copyWith(color: cs.primary, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('atau klik untuk membuka File Picker Web', style: tt.bodySmall),
                      ]),
                    ),
                  ),
                ),
              ],
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Result model returned by _MetaInputSheet
// ─────────────────────────────────────────────────────────────────────────────
class _MetaResult {
  final Position? position;
  final String? address;
  final String? city;
  final String? province;
  const _MetaResult({this.position, this.address, this.city, this.province});
}

// ─────────────────────────────────────────────────────────────────────────────
// Meta input sheet — self-contained GPS + description before saving
// ─────────────────────────────────────────────────────────────────────────────
class _MetaInputSheet extends StatefulWidget {
  final TextEditingController descController;
  final int fileCount;

  const _MetaInputSheet({
    required this.descController,
    required this.fileCount,
  });

  @override
  State<_MetaInputSheet> createState() => _MetaInputSheetState();
}

class _MetaInputSheetState extends State<_MetaInputSheet> {
  bool _isFetchingLocation = false;
  Position? _position;
  String? _address;
  String? _city;
  String? _province;

  // ── GPS fetch ──────────────────────────────────────────────────────────────
  Future<void> _getLocation() async {
    if (kIsWeb) {
      _snack('GPS tidak didukung di Web.');
      return;
    }
    setState(() => _isFetchingLocation = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _snack('Aktifkan layanan lokasi di perangkat.');
        return;
      }
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) {
          _snack('Izin lokasi ditolak.');
          return;
        }
      }
      if (perm == LocationPermission.deniedForever) {
        _snack('Izin lokasi ditolak permanen. Buka Pengaturan.');
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      String? addr;
      String? city;
      String? province;
      try {
        final marks = await placemarkFromCoordinates(pos.latitude, pos.longitude);
        if (marks.isNotEmpty) {
          final p = marks.first;
          final parts = [p.street, p.subLocality].where((s) => s != null && s.isNotEmpty).toList();
          addr = parts.isNotEmpty ? parts.join(', ') : null;
          city = p.locality?.isNotEmpty == true ? p.locality : p.subAdministrativeArea;
          province = p.administrativeArea;
        }
      } catch (_) {}

      if (mounted) {
        setState(() {
          _position = pos;
          _address = addr;
          _city = city;
          _province = province;
        });
        _snack('Lokasi GPS berhasil diambil ✓', success: true);
      }
    } catch (e) {
      if (mounted) _snack('Gagal mengambil lokasi: $e');
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  void _clearLoc() => setState(() {
        _position = null;
        _address = null;
        _city = null;
        _province = null;
      });

  void _snack(String msg, {bool success = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: success ? Colors.green.shade700 : Colors.red.shade700,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  String get _locationLabel {
    if (_position == null) return 'Belum ada lokasi';
    final parts = [_city, _province].where((s) => s != null && s.isNotEmpty).toList();
    if (parts.isNotEmpty) return parts.join(', ');
    return '${_position!.latitude.toStringAsFixed(5)}, ${_position!.longitude.toStringAsFixed(5)}';
  }

  @override
  Widget build(BuildContext context) {
    final cs = context.cs;
    final tt = context.tt;
    final hasLoc = _position != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: cs.surfaceContainerLow,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Handle
            Center(
              child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: cs.onSurfaceVariant.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Title
            Row(children: [
              Icon(Icons.tune_rounded, color: cs.primary),
              const SizedBox(width: 10),
              Text(
                'Detail Media (${widget.fileCount} file)',
                style: tt.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
            ]),
            const SizedBox(height: 20),

            // ── Description ───────────────────────────────────────────────
            Text('Deskripsi (opsional)', style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: widget.descController,
              maxLines: 3,
              maxLength: 300,
              decoration: InputDecoration(
                hintText: 'Tambahkan deskripsi untuk foto/video ini...',
                filled: true,
                fillColor: cs.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
                counterStyle: TextStyle(color: cs.onSurfaceVariant, fontSize: 11),
              ),
            ),
            const SizedBox(height: 16),

            // ── Location ──────────────────────────────────────────────────
            Text('Lokasi GPS (opsional)', style: tt.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(children: [
                Icon(
                  hasLoc ? Icons.gps_fixed_rounded : Icons.gps_not_fixed_rounded,
                  color: hasLoc ? const Color(0xFF3D6FE8) : cs.onSurfaceVariant,
                  size: 22,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    _locationLabel,
                    style: tt.bodyMedium?.copyWith(
                      color: hasLoc ? cs.onSurface : cs.onSurfaceVariant,
                      fontStyle: hasLoc ? FontStyle.normal : FontStyle.italic,
                    ),
                  ),
                ),
                if (_isFetchingLocation)
                  const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                else if (hasLoc)
                  IconButton(icon: const Icon(Icons.close_rounded, size: 18), onPressed: _clearLoc, tooltip: 'Hapus lokasi')
                else
                  TextButton.icon(
                    onPressed: _getLocation,
                    icon: const Icon(Icons.my_location_rounded, size: 16),
                    label: const Text('Ambil'),
                  ),
              ]),
            ),
            const SizedBox(height: 28),

            // ── Buttons ───────────────────────────────────────────────────
            Row(children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop<_MetaResult>(context, null),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: () => Navigator.pop<_MetaResult>(
                    context,
                    _MetaResult(position: _position, address: _address, city: _city, province: _province),
                  ),
                  icon: const Icon(Icons.save_rounded),
                  label: const Text('Simpan'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
