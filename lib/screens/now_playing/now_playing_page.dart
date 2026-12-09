import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_player/interfaces/splixer_resource_types.dart';
import 'package:flutter_player/playback_engines/playback_types.dart';
import 'package:flutter_player/services/playback_service.dart';
import 'package:flutter_player/services/station_service.dart';

import '../../entities/mix.dart';
import '../../entities/sessions/content_to_play.dart';
import '../../entities/sessions/items_to_play.dart';
import '../../entities/sessions/listener_item.dart';
import '../common/app_nav_bar.dart';

/// Shows what [PlaybackService] is currently playing: the mix, the show
/// and host, and the details of the current content item.
///
/// Rebuilds whenever the service sends a
/// [PlaybackNotificationType.contentItemChanged] or
/// [PlaybackNotificationType.mixStarted] notification, and whenever the
/// player's status changes (so the play/pause button stays current).
class const NowPlayingPage({super.key}) extends StatefulWidget {
  @override
  State<NowPlayingPage> createState() => _NowPlayingPageState();
}

class _NowPlayingPageState extends State<NowPlayingPage> {
  static const _refreshTypes = {
    PlaybackNotificationType.contentItemChanged,
    PlaybackNotificationType.mixStarted,
  };

  final _playbackService = PlaybackService();
  final _subscriptions = <StreamSubscription<Object>>[];

  /// True while a [StationService.addListenerItem] request is in flight.
  bool _addingListenerItem = false;

  @override
  void initState() {
    super.initState();
    _subscriptions
      ..add(
        _playbackService.playbackNotifications
            .where((n) => _refreshTypes.contains(n.type))
            .listen((_) => _refresh()),
      )
      ..add(_playbackService.playbackStatus.listen((_) => _refresh()));
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  /// Saves what is playing as a [ListenerItem] on the listener's instance.
  Future<void> _addListenerItem() async {
    final content = _playbackService.currentContentPlaying;
    if (content != null) {
      setState(() => _addingListenerItem = true);
      try {
        await StationService().addListenerItem(content.uid, SplixerResourceTypes.playbackLog);
      } finally {
        if (mounted) setState(() => _addingListenerItem = false);
      }
    }
  }

  @override
  void dispose() {
    for (final subscription in _subscriptions) {
      subscription.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Read the service on every build: the page may be pushed after the
    // mixStarted notification has already gone out.
    final mix = _playbackService.currentMix;
    final media = _playbackService.currentItemPlaying;
    final content = _playbackService.currentContentPlaying?.content;

    return CupertinoPageScaffold(
      navigationBar: appNavBar(
        title: Text(mix?.safeName ?? 'Now Playing'),
        current: AppSection.nowPlaying,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CoverArt(_imageUrl(content, media, mix)),
              const SizedBox(height: 16),
              _PlaybackControls(
                showPlay: _playbackService.canResumePlayback(),
                canSkip: media != null && _playbackService.canSkip,
                onTogglePlayback: () {
                  _playbackService.togglePlayback(eventSource: 'now_playing');
                  _refresh();
                },
                onSkip: () {
                  _playbackService.skipSegment(eventSource: 'now_playing');
                  _refresh();
                },
                onLike: _addingListenerItem ? null : _addListenerItem,
              ),
              const SizedBox(height: 16),
              if (content != null)
                _ContentDetails(content)
              else
                const _WaitingForContent(),
              const SizedBox(height: 24),
              _SourceDetails(mix, media),
            ],
          ),
        ),
      ),
    );
  }

  /// Cover art for the content, falling back to the show, then the mix.
  String? _imageUrl(ContentItem? content, MediaToPlay? media, Mix? mix) {
    for (var url in [content?.coverArtUrl, media?.show?.imageUrl, mix?.imageUrl]) {
      if (url != null && url.isNotEmpty) return url;
    }
    return null;
  }
}

/// Square artwork, with a placeholder when there is no image or it fails.
class const _CoverArt(final String? imageUrl) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: url == null
                ? const _CoverPlaceholder()
                : Image.network(
                    url,
                    key: ValueKey(url),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => const _CoverPlaceholder(),
                  ),
          ),
        ),
      ),
    );
  }
}

class const _CoverPlaceholder() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: CupertinoColors.systemGrey5.resolveFrom(context),
      child: Icon(
        CupertinoIcons.music_note_2,
        size: 96,
        color: CupertinoColors.systemGrey.resolveFrom(context),
      ),
    );
  }
}

/// Heart, play/pause and skip buttons.
///
/// [showPlay] shows the play icon (playback is paused or failed to start)
/// instead of pause. Skip is disabled when [canSkip] is false, and the
/// heart when [onLike] is null.
class const _PlaybackControls({
  required final bool showPlay,
  required final bool canSkip,
  required final VoidCallback onTogglePlayback,
  required final VoidCallback onSkip,
  required final VoidCallback? onLike,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // Same size as the skip button so play/pause stays centred.
        CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(56, 56),
          onPressed: onLike,
          child: const Icon(
            CupertinoIcons.heart,
            size: 32,
            semanticLabel: 'Add to my items',
          ),
        ),
        const SizedBox(width: 24),
        CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(72, 72),
          onPressed: onTogglePlayback,
          child: Icon(
            showPlay
                ? CupertinoIcons.play_circle_fill
                : CupertinoIcons.pause_circle_fill,
            size: 72,
            semanticLabel: showPlay ? 'Play' : 'Pause',
          ),
        ),
        const SizedBox(width: 24),
        CupertinoButton(
          padding: EdgeInsets.zero,
          minimumSize: const Size(56, 56),
          onPressed: canSkip ? onSkip : null,
          child: const Icon(
            CupertinoIcons.forward_end_fill,
            size: 36,
            semanticLabel: 'Skip',
          ),
        ),
      ],
    );
  }
}

/// Title, artist, release and the rest of the current content item.
class const _ContentDetails(final ContentItem content) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final secondary = CupertinoColors.secondaryLabel.resolveFrom(context);
    final release = _joinNonEmpty([
      content.releaseName,
      content.labelName,
      content.releaseDate,
    ]);
    final broadcastedAt = content.broadcastedAt;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _nonEmpty(content.name) ?? 'Untitled',
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
        ),
        if (_nonEmpty(content.performerName) case final performer?)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(performer, style: const TextStyle(fontSize: 18)),
          ),
        if (release != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(release, style: TextStyle(fontSize: 14, color: secondary)),
          ),
        if (broadcastedAt != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              'Aired ${_formatDateTime(broadcastedAt)}',
              style: TextStyle(fontSize: 14, color: secondary),
            ),
          ),
        if (_nonEmpty(content.comment) case final comment?)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(comment, style: const TextStyle(fontSize: 15)),
          ),
      ],
    );
  }
}

class const _WaitingForContent() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        CupertinoActivityIndicator(),
        SizedBox(width: 12),
        Text('Waiting for track information…'),
      ],
    );
  }
}

/// Where the content comes from: the mix, show and host.
class const _SourceDetails(final Mix? mix, final MediaToPlay? media)
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final show = media?.show ?? mix?.show;
    final showName = (mix?.displayShow ?? true) ? _nonEmpty(show?.name) : null;
    final hostName = (mix?.displayHost ?? true)
        ? _nonEmpty(media?.host?.name) ??
              _nonEmpty(show?.hostName) ??
              _nonEmpty(mix?.hostName)
        : null;

    final rows = <Widget>[
      if (mix case final mix?)
        _row(context, CupertinoIcons.music_albums, mix.safeName, mix.tagLine),
      if (showName != null) _row(context, CupertinoIcons.radiowaves_right, showName, null),
      if (hostName != null) _row(context, CupertinoIcons.person, hostName, null),
    ];
    if (rows.isEmpty) return const SizedBox.shrink();

    return CupertinoListSection.insetGrouped(
      margin: EdgeInsets.zero,
      header: const Text('Playing From'),
      children: rows,
    );
  }

  Widget _row(BuildContext context, IconData icon, String title, String? subtitle) {
    return CupertinoListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: _nonEmpty(subtitle) != null ? Text(subtitle!) : null,
    );
  }
}

// Helpers

String? _nonEmpty(String? value) =>
    (value == null || value.trim().isEmpty) ? null : value;

String? _joinNonEmpty(List<String?> values) {
  final parts = values.map(_nonEmpty).whereType<String>().toList();
  return parts.isEmpty ? null : parts.join(' · ');
}

String _formatDateTime(DateTime value) {
  const months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final local = value.toLocal();
  final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
  final minute = local.minute.toString().padLeft(2, '0');
  final period = local.hour < 12 ? 'AM' : 'PM';
  return '${months[local.month - 1]} ${local.day}, ${local.year} $hour:$minute $period';
}
