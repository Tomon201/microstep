import 'package:flutter/material.dart';

import '../../features/sync_and_media/domain/entities/sync_media_entities.dart';
import '../../features/sync_and_media/domain/usecases/sync_media_usecases.dart';
import '../../l10n/app_localizations.dart';
import '../di/injection_container.dart';
import '../media/device_media_picker.dart';
import '../theme/app_colors.dart';
import 'controller_dialog.dart';

/// Reusable image upload widget supporting device gallery/camera on mobile,
/// file picker on Web/Desktop, and optional direct URL entry.
class ImageUploadField extends StatefulWidget {
  const ImageUploadField({
    super.key,
    required this.imageUrl,
    required this.folder,
    required this.onChanged,
    this.label,
    this.compact = false,
    this.allowUrlInput = true,
  });

  final String? imageUrl;
  final MediaUploadFolder folder;
  final ValueChanged<String?> onChanged;
  final String? label;
  final bool compact;
  final bool allowUrlInput;

  @override
  State<ImageUploadField> createState() => _ImageUploadFieldState();
}

class _ImageUploadFieldState extends State<ImageUploadField> {
  bool _isUploading = false;

  Future<void> _pickAndUpload({required bool fromCamera}) async {
    final l10n = AppLocalizations.of(context);
    final picker = sl<DeviceMediaPicker>();
    final uploader = sl<UploadImageMediaUseCase>();

    final picked = fromCamera
        ? await picker.pickImageFromCamera()
        : await picker.pickImageFromGalleryOrFile();
    if (picked == null || !mounted) return;

    setState(() => _isUploading = true);
    final result = await uploader(
      UploadMediaParams(
        fileBytes: picked.bytes,
        fileName: picked.fileName,
        folder: widget.folder,
      ),
    );
    if (!mounted) return;
    setState(() => _isUploading = false);

    result.fold(
      onFailure: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(failure.message)),
        );
      },
      onSuccess: (uploaded) {
        widget.onChanged(uploaded.url);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.mediaUploadSuccess)),
        );
      },
    );
  }

  Future<void> _showUrlDialog() async {
    final l10n = AppLocalizations.of(context);
    final ctrl = TextEditingController(text: widget.imageUrl ?? '');
    await showDialogWithControllers<void>(
      context: context,
      controllers: [ctrl],
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.mediaEnterUrlAction),
        content: TextField(
          controller: ctrl,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(hintText: 'https://...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogCtx).pop(),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () {
              final cleaned = ctrl.text.trim();
              widget.onChanged(cleaned.isEmpty ? null : cleaned);
              Navigator.of(dialogCtx).pop();
            },
            child: Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final picker = sl<DeviceMediaPicker>();
    final hasImage = widget.imageUrl != null && widget.imageUrl!.trim().isNotEmpty;

    return Card(
      child: Padding(
        padding: EdgeInsets.all(widget.compact ? 12 : 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.label != null) ...[
              Text(
                widget.label!,
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
            ],
            if (_isUploading) ...[
              Row(
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(l10n.mediaUploading)),
                ],
              ),
              const SizedBox(height: 10),
              const LinearProgressIndicator(),
              const SizedBox(height: 10),
            ] else if (hasImage) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AspectRatio(
                  aspectRatio: widget.compact ? 16 / 7 : 16 / 9,
                  child: Image.network(
                    widget.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (ctx, err, stack) => Container(
                      color: theme.colorScheme.primary.withValues(alpha: 0.08),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _isUploading
                      ? null
                      : () => _pickAndUpload(fromCamera: false),
                  icon: const Icon(Icons.photo_library_outlined, size: 18),
                  label: Text(l10n.mediaPickGalleryOrFile),
                ),
                if (picker.supportsCamera)
                  OutlinedButton.icon(
                    onPressed: _isUploading
                        ? null
                        : () => _pickAndUpload(fromCamera: true),
                    icon: const Icon(Icons.photo_camera_outlined, size: 18),
                    label: Text(l10n.mediaPickCamera),
                  ),
                if (widget.allowUrlInput)
                  TextButton.icon(
                    onPressed: _isUploading ? null : _showUrlDialog,
                    icon: const Icon(Icons.link_rounded, size: 18),
                    label: Text(l10n.mediaEnterUrlAction),
                  ),
                if (hasImage)
                  TextButton.icon(
                    onPressed:
                        _isUploading ? null : () => widget.onChanged(null),
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      size: 18,
                      color: theme.colorScheme.error,
                    ),
                    label: Text(
                      l10n.mediaRemoveImage,
                      style: TextStyle(color: theme.colorScheme.error),
                    ),
                  ),
              ],
            ),
            if (!hasImage && !_isUploading)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Divider(height: 1, color: colors.cardBorder),
              ),
          ],
        ),
      ),
    );
  }
}
