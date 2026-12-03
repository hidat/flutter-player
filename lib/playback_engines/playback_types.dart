/// Translated from huijs-player `audio-player.ts` and `player-types.ts`.

/// Playback status event IDs (`HuiPlaybackStatusTypes`).
enum PlaybackStatusType {
  error(-100),
  suspended(-10),
  loading(0),
  started(10),
  reallyStarted(15),
  fileLoaded(20),
  paused(50),
  resumed(60),
  stopped(90),
  finished(100);

  const PlaybackStatusType(this.value);

  final int value;
}

/// Playback error types (`HuiPlaybackErrorTypes`).
enum PlaybackErrorType {
  noError(0),
  load(1),
  playback(2),
  general(3);

  const PlaybackErrorType(this.value);

  final int value;
}

/// Notices from the playback services meant for the UI (`PSNotificationTypes`).
enum PlaybackNotificationType {
  info,
  error,
  loadError,
  playbackError,
  outOfContent, // Tried to get more content from the server, couldn't, and are now silent
  almostOutOfContent, // Out of content but still playing, so don't interrupt
  mixPlayedOut, // Played the last media item in the mix, and are now silent
  outOfSkips,
  mixLoading, // Mix started loading
  mixLoaded,  // Mix loaded, but not started playing yet
  mixStarted, // New mix confirmed playing
  mixFinished, // Called when the mix is finished playing, either because it is complete/out of content, or stopped and a new mix is about to be loaded.
  firstAudioStarted,  // Fired the first time that audio starts playing
  schedulingItemChanged,  // Fired when a new media item is loaded and the Scheduling item (Show, Segment, MediaItem) associated with it is different from the previous.
  mediaItemChanged,
  contentItemChanged,
}

/// Notification coming out of the PlaybackService.
/// This will player status/errors as well as changes to content
class PlaybackNotification(
  final PlaybackNotificationType type, {
  final String? message,
  final Object? data,
}) {}



/// `HuiPlaybackProgressEvent`. [percDone] is a fraction from 0.0 to 1.0.
class PlaybackProgressEvent {
  const PlaybackProgressEvent({
    required this.source,
    required this.position,
    required this.duration,
    required this.percDone,
  });

  final Object? source;
  final Duration position;
  final Duration duration;
  final double percDone;
}

/// `HuiPlaybackStatusEvent`.
class PlaybackStatusEvent {
  const PlaybackStatusEvent({
    required this.source,
    required this.eventId,
    required this.playing,
    required this.paused,
    required this.reallyPlaying,
    this.errorType,
  });

  final Object? source;
  final PlaybackStatusType eventId;
  final bool playing;
  final bool paused;
  final bool reallyPlaying;
  final PlaybackErrorType? errorType;
}

/// `HuiPlaybackErrorEvent`.
class PlaybackErrorEvent {
  const PlaybackErrorEvent({
    required this.errorType,
    required this.message,
    required this.source,
  });

  final PlaybackErrorType errorType;
  final String message;
  final Object? source;
}

/// A media item that the player will play (`HuiMediaToPlay`).
class PlaybackMediaItem(
  final List<String> urls,
  final Object? source, {
  var Duration? duration,
  var DateTime? expiresAt,
}) {
  DateTime? startedAt;
  DateTime? finishedAt;
  bool playedThrough = false;

  void markStarted([DateTime? startedAt]) {
    this.startedAt = startedAt ?? DateTime.now();
  }

  void markFinished({bool playedThrough = true, DateTime? finishedAt}) {
    this.finishedAt = finishedAt ?? DateTime.now();
    this.playedThrough = playedThrough;
  }

  List<String> getPlaybackUrls() => urls;
}

/// Public interface that all Playback Engines must implement
abstract class PlaybackEngineInterface {
  bool init(Object config);

  void play(PlaybackMediaItem itemToPlay);

  //void retryPlay();
  void stop();

  void togglePlayback();

  int playbackStatus();

  Duration back(Duration amount);

  Duration forward(Duration amount);

  Duration position();

  Duration duration();

  void setPosition(Duration position);

  void setPlaybackRate(num rate);

  void pause();

  void resume();
}
