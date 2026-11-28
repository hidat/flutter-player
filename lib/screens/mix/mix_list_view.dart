import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_player/services/playback_service.dart';

import '../../entities/mix.dart';

class const MixListView(final Mix item, {final canPlay = true, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CupertinoListTile(
      leading: Icon(CupertinoIcons.music_note, weight: 900, size: 24),
      title: Text(item.safeName),
      subtitle: _tagLineWidget(),
      trailing: Icon(CupertinoIcons.play, weight: 900, size: 24),
      onTap: () => _playMix(),
    );
  }

  Widget? _tagLineWidget() {
    return item.tagLine?.isEmpty ?? true
        ? null
        : Text(item.safeTagLine);
  }

  FutureOr<bool> _playMix() async {
    if (canPlay) {
      var playbackService = PlaybackService();
      var session = await playbackService.playMix(item);
      if (session != null) {
        print('Session started ${session.sessionId}');
        return true;
      }
    }
    return false;
  }
}
