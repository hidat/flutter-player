import 'dart:async';
import 'dart:math';

import 'package:flutter_player/playback_engines/playback_engine.dart';
import 'package:flutter_player/playback_engines/playback_types.dart';
import 'package:just_audio/just_audio.dart';

/// A [PlaybackEngineBase] backed by a `just_audio` [AudioPlayer].
///
/// The base class's `on*` handlers are driven by the player's streams rather
/// than by the control methods, so state changes made outside this class
/// (for example from a lock-screen control) are still reported.
///
/// All positions and durations taken or returned by the control methods are
/// in milliseconds. Progress events from the base class are in seconds.
class JustAudioEngine extends PlaybackEngineBase {
  JustAudioEngine({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  final _subscriptions = <StreamSubscription<dynamic>>[];

  /// Incremented by every [play] call, so a superseded load can bail out.
  int _playGeneration = 0;

  /// True while [play] is loading a source. Errors are reported by [play]
  /// itself during that time, not by the player's error stream.
  bool _loadingSource = false;

  Duration _lastPosition = Duration.zero;

  /// Subscribes to the player's streams and applies [config].
  ///
  /// [config] may be a map with an optional `volume` (0.0 to 1.0) and
  /// `playbackRate`. Calling it again only reapplies the config.
  @override
  bool init(Object config) {
    if (config is Map) {
      final volume = config['volume'];
      if (volume is num) {
        this.volume = volume.toDouble();
        unawaited(_player.setVolume(this.volume));
      }
      final rate = config['playbackRate'];
      if (rate is num) {
        setPlaybackRate(rate);
      }
    }

    if (!playerEngineReady) {
      _subscriptions
        ..add(_player.playingStream.listen(_handlePlayingChanged))
        ..add(_player.processingStateStream.listen(_handleProcessingState))
        ..add(_player.durationStream.listen(_handleDuration))
        ..add(_player.positionStream.listen(_handlePosition))
        ..add(_player.errorStream.listen(_handlePlayerError));
      playerEngineReady = true;
    }
    return true;
  }

  /// Loads [itemToPlay] and starts playing it, trying each of its URLs in turn
  /// until one loads.
  @override
  void play(PlaybackMediaItem itemToPlay) {
    if (!playerEngineReady) {
      init(const {});
    }
    unawaited(_load(itemToPlay, ++_playGeneration));
  }

  Future<void> _load(PlaybackMediaItem item, int generation) async {
    if (playing.value) {
      onStopped(); // The current item is being replaced before it finished.
    }
    mediaToPlay = item;
    queuedToPlay = null;
    mediaDuration = 0;
    _lastPosition = Duration.zero;
    loadingSound();

    // Stop first, so the playing stream reports false then true and onPlay
    // runs even when switching from an item that was still playing.
    await _player.stop();
    if (generation != _playGeneration) return;

    final urls = item.getPlaybackUrls();
    if (urls.isEmpty) {
      handleError(PlaybackErrorType.load, 'No playback URLs for this item');
      return;
    }

    _loadingSource = true;
    Object? lastError;
    var loaded = false;
    try {
      for (final url in urls) {
        try {
          await _player.setUrl(url);
          loaded = true;
          break;
        } on PlayerInterruptedException {
          return; // A newer play() or stop() replaced this load.
        } catch (e) {
          lastError = e;
        }
        if (generation != _playGeneration) return;
      }
    } finally {
      if (generation == _playGeneration) {
        _loadingSource = false;
      }
    }
    if (generation != _playGeneration) return;

    if (!loaded) {
      handleError(PlaybackErrorType.load, _describe(lastError));
      return;
    }

    _startPlayer();
  }

  @override
  void stop() {
    _playGeneration++; // Cancel any load in progress.
    _loadingSource = false;
    if (playing.value || mediaToPlay != null) {
      onStopped();
    }
    unawaited(_player.stop());
  }

  @override
  void togglePlayback() {
    if (playing.value) {
      paused.value ? resume() : pause();
    } else {
      final media = mediaToPlay;
      if (media != null) {
        play(media);
      }
    }
  }

  @override
  int playbackStatus() {
    final PlaybackStatusType status;
    if (playbackStartError.value) {
      status = PlaybackStatusType.error;
    } else if (!playing.value) {
      status = switch (_player.processingState) {
        ProcessingState.loading ||
        ProcessingState.buffering => PlaybackStatusType.loading,
        ProcessingState.completed => PlaybackStatusType.finished,
        _ => PlaybackStatusType.stopped,
      };
    } else if (paused.value) {
      status = PlaybackStatusType.paused;
    } else if (reallyPlaying) {
      status = PlaybackStatusType.reallyStarted;
    } else {
      status = PlaybackStatusType.started;
    }
    return status.value;
  }

  /// Seeks back by [milliseconds] and returns the new position.
  @override
  num back(int milliseconds) {
    final target = max(0, _player.position.inMilliseconds - milliseconds);
    setPosition(target);
    return target;
  }

  /// Seeks forward by [milliseconds] and returns the new position.
  @override
  num forward(int milliseconds) {
    var target = _player.position.inMilliseconds + milliseconds;
    final total = duration();
    if (total > 0) {
      target = min(target, total.toInt());
    }
    setPosition(target);
    return target;
  }

  @override
  num position() => _player.position.inMilliseconds;

  @override
  num duration() =>
      _player.duration?.inMilliseconds ?? (mediaDuration * 1000).round();

  @override
  void setPosition(int timeAsMilliseconds) {
    unawaited(_player.seek(Duration(milliseconds: timeAsMilliseconds)));
  }

  @override
  void setPlaybackRate(num rate) {
    currentPlaybackRate = rate.toDouble();
    unawaited(_player.setSpeed(currentPlaybackRate));
  }

  @override
  void pause() {
    unawaited(_player.pause());
  }

  @override
  void resume() {
    if (playing.value && paused.value) {
      _startPlayer();
    }
  }

  /// Starts the player without awaiting it: `AudioPlayer.play()` completes
  /// only when playback pauses or stops. Errors arrive on the error stream.
  void _startPlayer() {
    unawaited(_player.play().catchError((Object e) {
      if (e is! PlayerInterruptedException) {
        handleError(PlaybackErrorType.playback, _describe(e));
      }
    }));
  }

  void _handlePlayingChanged(bool isPlaying) {
    if (isPlaying) {
      if (!playing.value) {
        onPlay();
      } else if (paused.value) {
        onResumed();
      }
    } else if (playing.value && !paused.value) {
      // onStopped, onFinished and handleError clear playing.value first, so
      // only a real pause gets here.
      onPaused();
    }
  }

  void _handleProcessingState(ProcessingState state) {
    // just_audio leaves `playing` true on completion, so this is the only
    // signal that the item played through.
    if (state == ProcessingState.completed && playing.value) {
      onFinished();
    }
  }

  void _handleDuration(Duration? duration) {
    if (duration != null && duration > Duration.zero) {
      onLoaded(duration.inMilliseconds / 1000);
    }
  }

  void _handlePosition(Duration position) {
    // Only report progress while the position actually moves, which is what
    // the base class treats as "really playing".
    final total = _player.duration;
    if (!playing.value ||
        paused.value ||
        total == null ||
        total <= Duration.zero ||
        position == _lastPosition) {
      return;
    }
    _lastPosition = position;
    onPlaybackProgress(
      total.inMilliseconds / 1000,
      position.inMilliseconds / 1000,
    );
  }

  void _handlePlayerError(PlayerException e) {
    if (_loadingSource) return; // play() reports load failures itself.
    handleError(PlaybackErrorType.playback, _describe(e));
  }

  String _describe(Object? error) => switch (error) {
        PlayerException(:final code, :final message) =>
          message ?? 'Player error $code',
        null => 'Unknown playback error',
        _ => error.toString(),
      };

  @override
  void dispose() {
    _playGeneration++;
    for (final subscription in _subscriptions) {
      unawaited(subscription.cancel());
    }
    _subscriptions.clear();
    unawaited(_player.dispose());
    super.dispose();
  }
}
