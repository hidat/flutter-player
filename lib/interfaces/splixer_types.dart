// Claude translated from player-services `interfaces/player-types.ts`.
//
// The values are kept as plain strings and ints, not enums, because the
// entities store them as the raw API values (for example `Mix.mediaType`) and
// the server may send values the player doesn't know about yet.

/// Type of content in a media item.
abstract final class MediaContentType {
  static const micBreak = 'MicBreak';
  static const music = 'Music';
  static const news = 'News';
  static const interview = 'Interview';
  static const combo = 'Combo'; // Should be renamed to 'Mixed', used for 'default' MediaTitles...
}

abstract final class SegmentType {
  static const studio = 'Studio';
  static const liveSet = 'LiveSet';
  static const story = 'Story';
}

abstract final class LicensingKlass {
  static const dmca = 'Dmca';
  static const direct = 'Direct';
}

abstract final class ProgramKlass {
  static const broadcastProgram = 'BroadcastProgram';
  static const artist = 'Artist';
  static const podcast = 'Podcast';
}

// Mixes

/// Primary type of content or purpose of the mix. This can then be used in
/// the playlist to control what is displayed.
abstract final class MixMediaType {
  static const broadcastMix = 'BroadcastMix'; // The original 'Remix' of broadcast segments
  static const broadcastArchive = 'BroadcastArchive'; // Sequentially played broadcast archive
  static const liveSession = 'LiveSession';
  static const story = 'Story';
  static const interview = 'Interview';
  static const podcast = 'Podcast';
}

abstract final class MixFilterKlass {
  static const staticFilter = 'StaticFilter'; // Path defines the channel's filter
  static const dynamicFilter = 'DynamicFilter'; // User can select what to filter based on the criteria in the
  static const showList = 'ShowList'; // Items listed in the mix_show_items
  static const segmentList = 'SegmentList'; // Items listed in mix_segment_items
}

abstract final class MixPlaybackType {
  static const continuous = 'Continuous'; // continuously play the segment - allowed to wrap around and start over
  static const timed = 'Timed'; // Play the given duration of content and then move on
  static const playAll = 'PlayAll'; // Play all the content and then move on
  static const playX = 'PlayX'; // Play X segments of content and then move on
  static const constrained = 'Constrained';
}

// This should die...
abstract final class MixMicBreakMode {
  static const on = 10; // Initially On
  static const alwaysOn = 20; // Always On, user can't turn off
  static const off = 100; // Initially Off
  static const alwaysOff = 110; // Always Off
}

/// What to do when a show based mix finishes playing, and there is nothing
/// queued up next.
enum PlayerAutoPlayModes {
  off(0), // Autoplay is off
  nextBroadcast(1), // Move to the show that was broadcast after the currently playing show
  prevEpisode(2), // Move to the previous show for this program
  randomShow(3); // Choose a random show

  const PlayerAutoPlayModes(this.value);
  final int value;
}
