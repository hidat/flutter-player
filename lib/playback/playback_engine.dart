import 'dart:async';

import 'package:flutter/foundation.dart';

import 'playback_types.dart';

/// Base class for audio player engines (`HuiAudioPlayer`).
///
/// Concrete engines implement the [PlaybackEngineBase] methods and call the
/// `on*` handlers from their underlying player's events. Angular signals are
/// translated to read-only getters and RxJS subjects to broadcast streams.
abstract class PlaybackEngineBase extends PlaybackEngineInterface {
  @protected
  bool reallyPlaying = false;
  @protected
  PlaybackMediaItem? mediaToPlay;
  @protected
  PlaybackMediaItem? queuedToPlay;
  @protected
  Duration mediaDuration = Duration.zero;
  @protected
  bool suspended = false;
  @protected
  double currentPlaybackRate = 1;
  @protected
  int itemsPlayed = 0;
  @protected
  double volume = 1.0;
  @protected
  bool playerEngineReady = false;
  @protected
  int wpFailSafeCount = 0;

  bool _playing = false;
  bool _paused = false;
  bool _playbackStartError = false;

  bool get playing => _playing;
  bool get paused => _paused;
  bool get playbackStartError => _playbackStartError;

  final _playbackStatusController =
  StreamController<PlaybackStatusEvent>.broadcast();
  final _playbackErrorController =
  StreamController<PlaybackErrorEvent>.broadcast();
  final _playbackProgressController =
  StreamController<PlaybackProgressEvent>.broadcast();

  Stream<PlaybackStatusEvent> get playbackStatusStream =>
      _playbackStatusController.stream;
  Stream<PlaybackErrorEvent> get playbackErrorStream =>
      _playbackErrorController.stream;
  Stream<PlaybackProgressEvent> get playbackProgressStream =>
      _playbackProgressController.stream;

  /// Builds a status event from the current state and broadcasts it.
  void _emitStatus(PlaybackStatusType eventId, {PlaybackErrorType? errorType}) {
    _playbackStatusController.add(PlaybackStatusEvent(
      source: mediaToPlay?.source,
      playing: _playing,
      paused: _paused,
      reallyPlaying: reallyPlaying,
      errorType: errorType,
      eventId: eventId,
    ));
  }

  @protected
  void onPlay() {
    _playing = true;
    reallyPlaying = false;
    suspended = false;
    _paused = false;
    wpFailSafeCount = 0;
    // Are we starting or resuming
    if (queuedToPlay != null) {
      mediaToPlay = queuedToPlay;
      queuedToPlay = null;
    }
    final media = mediaToPlay;
    if (media != null) {
      media.markStarted();
      _emitStatus(PlaybackStatusType.started);
    }
    itemsPlayed++;
  }

  @protected
  void onPaused() {
    _paused = true;
    wpFailSafeCount = 0;
    _emitStatus(PlaybackStatusType.paused);
  }

  @protected
  void onLoaded(Duration duration) {
    mediaDuration = duration;
    _emitStatus(PlaybackStatusType.fileLoaded);
  }

  @protected
  void onResumed() {
    _paused = false;
    _emitStatus(PlaybackStatusType.resumed);
  }

  @protected
  void onStopped() {
    _playing = false;
    reallyPlaying = false;
    _paused = false;
    mediaToPlay?.markFinished(playedThrough: false);
    _emitStatus(PlaybackStatusType.stopped);
  }

  @protected
  void onFinished() {
    _playing = false;
    reallyPlaying = false;
    _paused = false;
    mediaToPlay?.markFinished();
    _emitStatus(PlaybackStatusType.finished);
  }

  /// Handles the media progress event.
  ///
  /// [duration] is the media duration and [position] the current position.
  @protected
  void onPlaybackProgress(Duration duration, Duration position) {
    suspended = false;
    if (!reallyPlaying) {
      reallyPlaying = true; // If we have activity, then we are really playing....
      _playbackStartError = false;
      _emitStatus(PlaybackStatusType.reallyStarted);
    }

    final percDone = duration > Duration.zero
        ? position.inMicroseconds / duration.inMicroseconds
        : 0.0;
    _playbackProgressController.add(PlaybackProgressEvent(
      source: mediaToPlay?.source,
      position: position,
      duration: duration,
      percDone: percDone,
    ));
  }

  @protected
  void loadingSound() {
    _playing = false;
    reallyPlaying = false;
    _paused = false;
    _emitStatus(PlaybackStatusType.loading);
  }

  @protected
  void handleError(PlaybackErrorType type, String msg) {
    wpFailSafeCount = 0;
    _playing = false;
    reallyPlaying = false;
    _paused = false;
    if (type == PlaybackErrorType.playback) {
      _playbackStartError = true;
    }
    _emitStatus(PlaybackStatusType.error, errorType: type);
    _playbackErrorController.add(PlaybackErrorEvent(
      errorType: type,
      message: msg,
      source: mediaToPlay?.source,
    ));
  }

  /// Programmatic way to get current playback status.
  PlaybackStatusEvent getPlaybackStatus() {
    return PlaybackStatusEvent(
      eventId: PlaybackStatusType.fileLoaded,
      source: mediaToPlay?.source,
      playing: _playing,
      paused: _paused,
      reallyPlaying: reallyPlaying,
    );
  }

  /// Closes the streams. Not in the TypeScript original, which
  /// relied on garbage collection.
  @mustCallSuper
  void dispose() {
    _playbackStatusController.close();
    _playbackErrorController.close();
    _playbackProgressController.close();
  }
}
