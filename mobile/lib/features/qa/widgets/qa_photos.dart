import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../shared/theme/tokens.dart';
import '../qa_provider.dart';

/// Photos on a quality record, as thumbnails. A tap opens one full screen, to
/// zoom into the crack or the honeycombing it is evidence of.
class QaPhotoStrip extends StatelessWidget {
  const QaPhotoStrip({super.key, required this.urls, this.size = 88, this.label});

  final List<String> urls;
  final double size;

  /// Read out with each photo: "Defect photo 2 of 3".
  final String? label;

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: size,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, __) => const SizedBox(width: Space.sm),
        itemBuilder: (context, i) => Semantics(
          button: true,
          label: '${label ?? 'Photo'} ${i + 1} of ${urls.length}',
          child: InkWell(
            borderRadius: Radii.controlAll,
            onTap: () => showQaPhoto(context, urls[i]),
            child: ClipRRect(
              borderRadius: Radii.controlAll,
              child: _NetworkThumb(url: urls[i], size: size),
            ),
          ),
        ),
      ),
    );
  }
}

class _NetworkThumb extends StatelessWidget {
  const _NetworkThumb({required this.url, required this.size});

  final String url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget box([Widget? child]) => Container(width: size, height: size, color: scheme.surfaceContainer, child: child);
    return CachedNetworkImage(
      imageUrl: url,
      width: size,
      height: size,
      fit: BoxFit.cover,
      placeholder: (_, __) => box(),
      errorWidget: (_, __, ___) => box(Icon(Icons.broken_image_outlined, color: scheme.outline)),
    );
  }
}

/// One photo, full screen, pinch to zoom.
Future<void> showQaPhoto(BuildContext context, String url) => showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                maxScale: 5,
                child: CachedNetworkImage(
                  imageUrl: url,
                  fit: BoxFit.contain,
                  errorWidget: (_, __, ___) =>
                      const Center(child: Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48)),
                ),
              ),
            ),
            Positioned(
              top: Space.md,
              right: Space.md,
              child: IconButton.filledTonal(
                tooltip: 'Close',
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(dialogContext),
              ),
            ),
          ],
        ),
      ),
    );

/// Camera and gallery buttons, then the photos attached so far. A photo taken
/// without signal stays on the phone and is shown as such, so nobody takes it
/// twice thinking the first one was lost.
class QaPhotoPicker extends StatelessWidget {
  const QaPhotoPicker({
    super.key,
    required this.photos,
    required this.onAdd,
    required this.onRemove,
    this.busy = false,
    this.enabled = true,
    this.max = 6,
  });

  final List<QaPhoto> photos;
  final ValueChanged<ImageSource> onAdd;
  final ValueChanged<int> onRemove;
  final bool busy;
  final bool enabled;
  final int max;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canAdd = enabled && !busy && photos.length < max;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: canAdd ? () => onAdd(ImageSource.camera) : null,
                icon: busy
                    ? const SizedBox(width: Sizes.iconInline, height: Sizes.iconInline, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.photo_camera_outlined),
                label: const Text('Camera'),
              ),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: canAdd ? () => onAdd(ImageSource.gallery) : null,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
              ),
            ),
          ],
        ),
        if (photos.isNotEmpty) ...[
          const SizedBox(height: Space.sm),
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: photos.length,
              separatorBuilder: (_, __) => const SizedBox(width: Space.sm),
              itemBuilder: (context, i) => _PickedTile(
                photo: photos[i],
                onRemove: enabled ? () => onRemove(i) : null,
              ),
            ),
          ),
        ],
        if (photos.any((p) => p.pending != null)) ...[
          const SizedBox(height: Space.xs),
          Text('Photos marked "On phone" upload with the record when there is signal.',
              style: theme.textTheme.bodySmall),
        ],
      ],
    );
  }
}

class _PickedTile extends StatelessWidget {
  const _PickedTile({required this.photo, this.onRemove});

  final QaPhoto photo;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const size = 76.0;
    final Widget image = photo.url != null
        ? _NetworkThumb(url: photo.url!, size: size)
        : Image.memory(
            base64Decode(photo.pending!['data'] ?? ''),
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                Container(width: size, height: size, color: theme.colorScheme.surfaceContainer),
          );
    return Stack(
      children: [
        ClipRRect(borderRadius: Radii.controlAll, child: image),
        if (photo.pending != null)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 2),
              decoration: const BoxDecoration(
                color: Colors.black54,
                borderRadius: BorderRadius.vertical(bottom: Radii.control),
              ),
              child: const Text('On phone',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 10)),
            ),
          ),
        if (onRemove != null)
          Positioned(
            top: 0,
            right: 0,
            child: Semantics(
              button: true,
              label: 'Remove photo',
              child: InkWell(
                onTap: onRemove,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(color: Colors.black54, shape: BoxShape.circle),
                  child: const Icon(Icons.close, size: 14, color: Colors.white),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
