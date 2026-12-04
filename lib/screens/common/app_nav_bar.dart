import 'package:cupertino_ui/cupertino_ui.dart';

import '../../services/playback_service.dart';
import '../listener/listener_page.dart';
import '../now_playing/now_playing_page.dart';

/// The app-wide pages reachable from every navigation bar.
///
/// A page that is one of these passes itself as `current` to [appNavBar] or
/// [appSliverNavBar], so its own button is left out.
enum AppSection { nowPlaying, listener }

/// The app's standard navigation bar, with the app-wide actions on the right.
///
/// Use it for every page's [CupertinoPageScaffold.navigationBar]. With no
/// [title], the bar shows the route's title (the `title` given to
/// [CupertinoPageRoute]). The back button is added automatically.
CupertinoNavigationBar appNavBar({Widget? title, AppSection? current}) {
  return CupertinoNavigationBar(
    middle: title,
    trailing: AppNavActions(current: current),
  );
}

/// The large-title (collapsing) version of [appNavBar], for pages built from
/// a [CustomScrollView].
CupertinoSliverNavigationBar appSliverNavBar({
  required Widget largeTitle,
  AppSection? current,
}) {
  return CupertinoSliverNavigationBar(
    largeTitle: largeTitle,
    trailing: AppNavActions(current: current),
  );
}

/// The Now Playing and Listener buttons.
///
/// Now Playing is disabled until a mix has been started. It rebuilds on every
/// playback notification to pick that up.
class const AppNavActions({final AppSection? current, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final playbackService = PlaybackService();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (current != AppSection.nowPlaying)
          StreamBuilder(
            stream: playbackService.playbackNotifications,
            builder: (context, _) => _NavButton(
              icon: CupertinoIcons.music_note_2,
              label: 'Now Playing',
              onPressed: playbackService.currentMix == null
                  ? null
                  : () => _push(context, 'Now Playing', const NowPlayingPage()),
            ),
          ),
        if (current != AppSection.listener)
          _NavButton(
            icon: CupertinoIcons.person_crop_circle,
            label: 'Listener',
            onPressed: () => _push(context, 'Listener', const ListenerPage()),
          ),
      ],
    );
  }

  void _push(BuildContext context, String title, Widget page) {
    Navigator.of(context).push(
      CupertinoPageRoute(title: title, builder: (context) => page),
    );
  }
}

class const _NavButton({
  required final IconData icon,
  required final String label,
  required final VoidCallback? onPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CupertinoButton(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      minimumSize: const Size(36, 36),
      onPressed: onPressed,
      child: Icon(icon, size: 24, semanticLabel: label),
    );
  }
}
