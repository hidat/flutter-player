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

/// `HuiPlaybackProgressEvent`. [position] and [duration] are in seconds.
class PlaybackProgressEvent {
  const PlaybackProgressEvent({
    required this.source,
    required this.position,
    required this.duration,
    required this.percDone,
  });

  final Object? source;
  final double position;
  final double duration;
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
  var double? duration,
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

  num back(int milliseconds);

  num forward(int milliseconds);

  num position();

  num duration();

  void setPosition(int timeAsMilliseconds);

  void setPlaybackRate(num rate);

  void pause();

  void resume();
}
