// Translated from ng-player-services `playback-queue.service.ts`.

import 'package:flutter_player/entities/mix.dart';
import 'package:flutter_player/entities/sessions/items_to_play.dart';

/*
What do we want to be able to do?
- Skip to the next segment in the current show
- Know if the current show is done playing
- Queue up the next mixes
- Jump to the next show when the current segment is finished
- Jump to the next queued mix when the current segment is finished
- Jump to the next mix when the current mix is finished (but what is finished?)
- take a detour that stops playback of current show, plays a segment, and then returns to where you were
*/

// Some thoughts around creating an 'actions' queue
enum PlaybackActions {
  playMixAll,
  playMixHour,
  playToEndOfHour,
  takeDetour,
}

class PlaybackAction {
  PlaybackActions action = PlaybackActions.playMixAll;
  String? sourceId;
}

/// Helper to the playback service that keeps track of queued mixes and
/// segments. Built to work with the steering wheel, and replaces the old
/// scheduling class.
class PlaybackQueue {
  /// Mixes queued to play next, not including the current mix. These have NOT
  /// been scheduled.
  final List<Mix> _mixQueue = [];

  // What actions to take when the current media item is finished playing
  //protected nextQueueAction: SteeringActionToTake | undefined;

  /// Schedulable items, either shows or segments. This is the user's
  /// perspective of what is playing.
  final List<PlayerItemToPlay> _itemsToPlay = [];
  int _currentItemToPlay = 0;

  /// The files that are being played.
  final List<MediaToPlay> _mediaToPlay = [];
  int _currentMediaToPlay = 0;

  /// Enqueues [mix] to be played after the current one finishes, at the front
  /// of the queue if [addToStart] is true.
  void addMixToQueue(Mix mix, {bool addToStart = false}) {
    if (addToStart) {
      _mixQueue.insert(0, mix);
    } else {
      _mixQueue.add(mix);
    }
  }

  /// Whether at least one mix is waiting in the queue.
  bool hasMixQueued() => _mixQueue.isNotEmpty;

  /// Dequeues and returns the next mix, or null if the queue is empty.
  Mix? getNextMix() => _mixQueue.isNotEmpty ? _mixQueue.removeAt(0) : null;

  void _addSegmentsToQueue(SegmentToPlay segmentToPlay) {
    _itemsToPlay.add(segmentToPlay);
    MediaToPlay? firstInSegment;
    MediaToPlay? lastInSegment;
    for (final mtp in segmentToPlay.mediaToPlay) {
      lastInSegment = mtp;
      firstInSegment ??= mtp;
      mtp.schedulingItem = segmentToPlay;
      mtp.segment = segmentToPlay.segment;
      mtp.host = segmentToPlay.host;
      mtp.show = segmentToPlay.show;
      _mediaToPlay.add(mtp);
    }
    firstInSegment?.firstInItem = true;
    lastInSegment?.lastInItem = true;
  }

  void _addShowsToQueue(ShowToPlay showToPlay) {
    _itemsToPlay.add(showToPlay);
    MediaToPlay? firstInShow;
    MediaToPlay? lastInShow;
    for (final stp in showToPlay.segmentsToPlay) {
      for (final mtp in stp.mediaToPlay) {
        lastInShow = mtp;
        firstInShow ??= mtp;
        mtp.schedulingItem = showToPlay;
        mtp.show = showToPlay.show;
        mtp.host = showToPlay.host;
        mtp.segment = stp.segment;
        _mediaToPlay.add(mtp);
      }
    }
    firstInShow?.firstInItem = true;
    lastInShow?.lastInItem = true;
  }

  /// Adds generic items to play to the queue, working out what type of item
  /// each one is.
  void addItemsToQueue(List<PlayerItemToPlay> items) {
    for (final item in items) {
      switch (item) {
        case ShowToPlay():
          _addShowsToQueue(item);
        case SegmentToPlay():
          _addSegmentsToQueue(item);
        case MediaToPlay():
          _addMediaToPlay([item]);
      }
    }
  }

  /// Adds the given media to play to the queue.
  void _addMediaToPlay(Iterable<MediaToPlay> mediasToPlay) {
    _mediaToPlay.addAll(mediasToPlay);
  }

  /// Whether there are unconsumed media items remaining in the queue.
  bool hasMediaToPlay() => _mediaToPlay.length > _currentMediaToPlay;

  /// Whether the queue is empty and the caller should fetch more content.
  bool needsMediaToPlay() => !hasMediaToPlay();

  /// Advances the media cursor and returns the next [MediaToPlay].
  ///
  /// Returns null if the queue is exhausted. Callers are responsible for
  /// fetching more.
  MediaToPlay? getNextMediaItem() {
    MediaToPlay? chosenItem;
    var done = false;
    while (_currentMediaToPlay < _mediaToPlay.length && !done) {
      chosenItem = _mediaToPlay[_currentMediaToPlay];
      _currentMediaToPlay++;
      //if (this._playMicBreaks || chosenItem.mediaType !== 'MicBreak') {
      done = true;
    }
    return chosenItem;
  }

  /// Repositions the media cursor so [mediaItem] plays next. Used when the
  /// user taps a specific track in the queue UI.
  ///
  /// The item is matched by uid within its scheduling item. Returns true if
  /// it was found and the cursor moved.
  bool gotoMediaItem(MediaToPlay mediaItem) {
    final miUid = mediaItem.uid;
    final siUid = mediaItem.schedulingItem?.uid;

    for (var index = 0; index < _mediaToPlay.length; index++) {
      final mtp = _mediaToPlay[index];
      if (mtp.uid == miUid &&
          (siUid == null || mtp.schedulingItem?.uid == siUid)) {
        _currentMediaToPlay = index;
        // Do we need to deal with scheduling item???
        return true;
      }
    }
    return false;
  }

  /// Whether there is at least one scheduling item after the current one.
  bool hasItemToPlay() => _itemsToPlay.length > _currentItemToPlay + 1;

  /// Whether there are no more scheduling items and the caller should fetch
  /// more.
  bool needsItemToPlay() => !hasItemToPlay();

  /// Advances to the next scheduling item and moves the media cursor to its
  /// first file.
  ///
  /// Returns the first [MediaToPlay] for the next item, or null if none is
  /// available.
  MediaToPlay? getNextItemToPlay() {
    MediaToPlay? result;
    if (hasItemToPlay()) {
      _currentItemToPlay++;
      final itemToPlay = _itemsToPlay[_currentItemToPlay];

      // Find first media to play for this scheduling item
      for (var i = _currentMediaToPlay; i < _mediaToPlay.length; i++) {
        if (identical(_mediaToPlay[i].schedulingItem, itemToPlay)) {
          _currentMediaToPlay = i;
          result = _mediaToPlay[i];
          break;
        }
      }
    }
    return result;
  }

  /// Discards all not-yet-played items by moving both cursors to the end of
  /// their queues. Called before loading a new mix so stale content doesn't
  /// play after the switch.
  void clearUnplayedItems() {
    _currentItemToPlay = _itemsToPlay.length;
    _currentMediaToPlay = _mediaToPlay.length;
  }
}
