// Translated from ng-player-services `event-tracker.interface.ts`.

import 'package:flutter_player/entities/mix.dart';
import 'package:flutter_player/entities/program.dart';
import 'package:flutter_player/entities/sessions/content_to_play.dart';
import 'package:flutter_player/entities/show.dart';

/// Standard way to send the 'what was playing' when an event occurred.
/// This can be included and transformed based on a station's needs.
class EventContentContext {
  const EventContentContext({
    this.position,
    this.duration,
    this.mix,
    this.program,
    this.show,
    this.content,
  });

  final Duration? position;
  final Duration? duration;
  final Mix? mix;
  final Program? program;
  final Show? show;
  final ContentItem? content;
}

class EventTrackerContext {
  const EventTrackerContext({
    this.eventType,
    this.eventSource,
    this.context,
    this.contentContext,
  });

  final String? eventType;
  final String? eventSource;
  final Map<String, Object?>? context;
  final EventContentContext? contentContext;
}

/// Event types the player sends as standard. Trackers accept any string, so
/// stations can add their own.
abstract final class EventTrackerStockEvents {
  static const resume = 'player_resume';
  static const pause = 'player_pause';
  static const fastForward = 'skip_forward';
  static const reverse = 'skip_backward';
  static const nextSegment = 'skip_next_segment';
  static const previousSegment = 'skip_previous_segment';
  static const restartSegment = 'skip_restart_segment';
  static const gotoSegment = 'skip_play_segment';
  static const mixStarted = 'mix_play';
  static const trackSkipped = 'skipped';
}

/// Turns an event's context into the flat map sent to the tracking backend.
typedef EventContextTransformerFunction = Map<String, Object?> Function(
  EventTrackerContext context,
);

/// Public interface that all event trackers must implement.
abstract class EventTrackerInterface {
  void trackEvent(String eventType, EventTrackerContext eventContext);

  // Helpers

  void playResumed(EventTrackerContext eventSource) {
    trackEvent(EventTrackerStockEvents.resume, eventSource);
  }

  void playPaused(EventTrackerContext eventSource) {
    trackEvent(EventTrackerStockEvents.pause, eventSource);
  }

  void playSkipForward(EventTrackerContext eventSource) {
    trackEvent(EventTrackerStockEvents.fastForward, eventSource);
  }

  void playSkipBackward(EventTrackerContext eventSource) {
    trackEvent(EventTrackerStockEvents.reverse, eventSource);
  }

  void playSkipNextSegment(EventTrackerContext eventSource) {
    trackEvent(EventTrackerStockEvents.nextSegment, eventSource);
  }

  void playSkipPreviousSegment(EventTrackerContext eventSource) {
    trackEvent(EventTrackerStockEvents.previousSegment, eventSource);
  }

  void playRestartSegment(EventTrackerContext eventSource) {
    trackEvent(EventTrackerStockEvents.restartSegment, eventSource);
  }

  void playSegment(EventTrackerContext eventSource) {
    trackEvent(EventTrackerStockEvents.gotoSegment, eventSource);
  }

  void mixStarted(EventTrackerContext eventSource) {
    trackEvent(EventTrackerStockEvents.mixStarted, eventSource);
  }

  void contentSkipped(EventTrackerContext eventSource) {
    trackEvent('skipped', eventSource);
  }

  void mixSaved(EventTrackerContext eventSource) {
    trackEvent('mix_saved', eventSource);
  }
}
