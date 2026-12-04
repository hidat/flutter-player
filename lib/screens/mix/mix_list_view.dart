import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_player/screens/now_playing/now_playing_page.dart';
import 'package:flutter_player/services/playback_service.dart';

import '../../entities/mix.dart';

class const MixListView(final Mix item, {final canPlay = true, final String? eventSource, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CupertinoListTile.notched(
      leading: Icon(CupertinoIcons.music_note, weight: 900, size: 24),
      title: Text(item.safeName),
      subtitle: _tagLineWidget(),
      trailing: Icon(CupertinoIcons.play, weight: 900, size: 24),
      onTap: () => _playMix(context),
    );
  }

  Widget? _tagLineWidget() {
    return item.tagLine?.isEmpty ?? true
        ? null
        : Text(item.safeTagLine);
  }

  FutureOr<bool> _playMix(BuildContext context) async {
    var success = false;
    if (canPlay) {
      var playbackService = PlaybackService();
      var src = eventSource ?? 'mix_list';
      success = await playbackService.playMix(item, eventSource: src);
      if (!context.mounted) return false;

      if (success) {
        Navigator.of(context).push(
            CupertinoPageRoute(
                title: item.safeName,
                builder: (context) => NowPlayingPage()
            ));
      }
    }
    return success;
  }
}
