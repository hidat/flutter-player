
import 'package:flutter_player/interfaces/event_tracker_interface.dart';

/// Analytics Tracker Service
///
/// A standardized way to track events of interest for analytics
/// Most likely this will be filled in with a Google Analytics implementation,
/// but for now we will start out with a no-op implementation.
class EventTrackerService extends EventTrackerInterface {
  // Singleton
  EventTrackerService._internal();
  static final EventTrackerService _singleton = EventTrackerService._internal();
  factory EventTrackerService() {
    return _singleton;
  }


  @override
  void trackEvent(String eventType, EventTrackerContext eventContext) {
    var nowS = DateTime.now().toIso8601String();
    print('$nowS: Tracking $eventType');
  }
}