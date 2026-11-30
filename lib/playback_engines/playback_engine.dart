import 'dart:async';

import 'package:flutter/foundation.dart';

import 'playback_types.dart';

/// Base class for audio player engines (`HuiAudioPlayer`).
///
/// Concrete engines implement the [PlaybackEngineBase] methods and call the
/// `on*` handlers from their underlying player's events. Angular signals are
/// translated to [ValueNotifier]s and RxJS subjects to broadcast streams.
abstract class PlaybackEngineBase extends PlaybackEngineInterface {
  @protected
  bool reallyPlaying = false;
  @protected
  PlaybackMediaItem? mediaToPlay;
  @protected
  PlaybackMediaItem? queuedToPlay;
  @protected
  double mediaDuration = 0;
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

  final playing = ValueNotifier<bool>(false);
  final paused = ValueNotifier<bool>(false);
  final playbackStartError = ValueNotifier<bool>(false);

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
      playing: playing.value,
      paused: paused.value,
      reallyPlaying: reallyPlaying,
      errorType: errorType,
      eventId: eventId,
    ));
  }

  @protected
  void onPlay() {
    playing.value = true;
    reallyPlaying = false;
    suspended = false;
    paused.value = false;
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
    paused.value = true;
    wpFailSafeCount = 0;
    _emitStatus(PlaybackStatusType.paused);
  }

  @protected
  void onLoaded(double duration) {
    mediaDuration = duration;
    _emitStatus(PlaybackStatusType.fileLoaded);
  }

  @protected
  void onResumed() {
    paused.value = false;
    _emitStatus(PlaybackStatusType.resumed);
  }

  @protected
  void onStopped() {
    playing.value = false;
    reallyPlaying = false;
    paused.value = false;
    mediaToPlay?.markFinished(playedThrough: false);
    _emitStatus(PlaybackStatusType.stopped);
  }

  @protected
  void onFinished() {
    playing.value = false;
    reallyPlaying = false;
    paused.value = false;
    mediaToPlay?.markFinished();
    _emitStatus(PlaybackStatusType.finished);
  }

  /// Handles the media progress event.
  ///
  /// [duration] is the media duration and [position] the current position,
  /// both in seconds.
  @protected
  void onPlaybackProgress(double duration, double position) {
    suspended = false;
    if (!reallyPlaying) {
      reallyPlaying = true; // If we have activity, then we are really playing....
      playbackStartError.value = false;
      _emitStatus(PlaybackStatusType.reallyStarted);
    }

    final percDone = position / duration;
    _playbackProgressController.add(PlaybackProgressEvent(
      source: mediaToPlay?.source,
      position: position,
      duration: duration,
      percDone: percDone,
    ));
  }

  @protected
  void loadingSound() {
    playing.value = false;
    reallyPlaying = false;
    paused.value = false;
    _emitStatus(PlaybackStatusType.loading);
  }

  @protected
  void handleError(PlaybackErrorType type, String msg) {
    wpFailSafeCount = 0;
    playing.value = false;
    reallyPlaying = false;
    paused.value = false;
    if (type == PlaybackErrorType.playback) {
      playbackStartError.value = true;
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
      playing: playing.value,
      paused: paused.value,
      reallyPlaying: reallyPlaying,
    );
  }

  /// Closes the streams and notifiers. Not in the TypeScript original, which
  /// relied on garbage collection.
  @mustCallSuper
  void dispose() {
    _playbackStatusController.close();
    _playbackErrorController.close();
    _playbackProgressController.close();
    playing.dispose();
    paused.dispose();
    playbackStartError.dispose();
  }
}
