import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';

/// Displays an optional lesson video link with a 16:9 preview (YouTube
/// thumbnail when applicable), host badge, copy action, and external launch.
class LessonVideoCard extends StatelessWidget {
  const LessonVideoCard({
    super.key,
    required this.videoUrl,
    this.compact = false,
  });

  final String videoUrl;
  final bool compact;

  static final RegExp _youtubeIdPattern = RegExp(r'^[a-zA-Z0-9_-]{11}$');

  static bool isValidVideoUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;
    final scheme = uri.scheme.toLowerCase();
    return (scheme == 'http' || scheme == 'https') && uri.host.isNotEmpty;
  }

  static String? extractYouTubeId(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null) return null;
    final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');

    String? candidate;
    if (host == 'youtu.be') {
      candidate = uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    } else if (host == 'youtube.com' ||
        host == 'm.youtube.com' ||
        host == 'music.youtube.com') {
      if (uri.path == '/watch') {
        candidate = uri.queryParameters['v'];
      } else if (uri.pathSegments.length >= 2 &&
          (uri.pathSegments.first == 'shorts' ||
              uri.pathSegments.first == 'embed' ||
              uri.pathSegments.first == 'live')) {
        candidate = uri.pathSegments[1];
      }
    }

    if (candidate != null && _youtubeIdPattern.hasMatch(candidate)) {
      return candidate;
    }
    return null;
  }

  static String videoHostLabel(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.host.isEmpty) return '';
    return uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
  }

  Future<void> _openVideo(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final uri = Uri.tryParse(videoUrl.trim());
    if (uri == null || !isValidVideoUrl(videoUrl)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.lessonVideoOpenError)),
        );
      }
      return;
    }
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.lessonVideoOpenError)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.lessonVideoOpenError)),
        );
      }
    }
  }

  Future<void> _copyLink(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: videoUrl.trim()));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.lessonVideoLinkCopied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = context.microstepColors;
    final ytId = extractYouTubeId(videoUrl);
    final hostLabel = videoHostLabel(videoUrl);

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: () => _openVideo(context),
            child: AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (ytId != null)
                    Image.network(
                      'https://img.youtube.com/vi/$ytId/hqdefault.jpg',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color:
                            theme.colorScheme.primary.withValues(alpha: 0.10),
                      ),
                    )
                  else
                    Container(
                      color: theme.colorScheme.primary.withValues(alpha: 0.10),
                    ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.scrim.withValues(
                        alpha: ytId != null ? 0.24 : 0.04,
                      ),
                    ),
                  ),
                  Center(
                    child: Container(
                      width: compact ? 48 : 60,
                      height: compact ? 48 : 60,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: theme.colorScheme.scrim.withValues(
                              alpha: 0.28,
                            ),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        size: compact ? 30 : 36,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ),
                  if (hostLabel.isNotEmpty)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surface.withValues(
                            alpha: 0.92,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.play_circle_outline_rounded,
                              size: 14,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              hostLabel,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hostLabel.isNotEmpty
                            ? hostLabel
                            : l10n.lessonVideoBadge,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        videoUrl.trim(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.62),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: l10n.lessonVideoCopyLinkTooltip,
                  onPressed: () => _copyLink(context),
                  icon: const Icon(Icons.copy_rounded, size: 18),
                ),
                if (!compact) ...[
                  const SizedBox(width: 4),
                  FilledButton.icon(
                    onPressed: () => _openVideo(context),
                    icon: const Icon(Icons.open_in_new_rounded, size: 18),
                    label: Text(l10n.lessonWatchVideoButton),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
