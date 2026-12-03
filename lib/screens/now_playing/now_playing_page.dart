
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_player/services/playback_service.dart';

class NowPlayingPage({super.key, }) extends StatelessWidget {
  final playbackService = PlaybackService();
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(child: Text('Starting to play mix'));
  }
}