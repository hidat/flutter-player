import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_player/screens/curated_mixes/branded_tag_list_page.dart';
import '../genres/genre_mixes_page.dart';
import '../hosts/host_list_page.dart';
import '../programs/program_list_page.dart';
import '../../services/station_service.dart';
import '../recents/recent_mixes_page.dart';

class StationLibraryPage extends StatelessWidget {
  StationLibraryPage({super.key});

  final StationService station = StationService();

  @override
  Widget build(BuildContext context) {
    return _ContentCategoriesView(
      selectedBrowserPage: '',
      onCategorySelected: (browserPage) => {
        if (browserPage == 'programs')
          {
            Navigator.of(context).push(
              CupertinoPageRoute(
                title: 'Broadcast Programs',
                builder: (context) => ProgramListPage(
                  station.defaultPrograms,
                  title: 'Broadcast Programs',
                ),
              ),
            ),
          }
        else if (browserPage == 'hosts')
          {
            Navigator.of(context).push(
              CupertinoPageRoute(
                title: 'Hosts',
                builder: (context) => HostListPage(station.hosts),
              ),
            ),
          }
        else if (browserPage == 'genres')
            {
              Navigator.of(context).push(
                CupertinoPageRoute(
                  title: 'Genres',
                  builder: (context) => GenreMixesPage(station.genres),
                ),
              ),
            }
          else if (browserPage == 'recents')
              {
                Navigator.of(context).push(
                  CupertinoPageRoute(
                    title: 'Recents',
                    builder: (context) => RecentMixesPage(station.recentMixes, title: 'Recent Shows On-Demand',),
                  ),
                ),
              }
            else if (browserPage == 'curated')
                {
                  Navigator.of(context).push(
                    CupertinoPageRoute(
                      title: 'Recents',
                      builder: (context) => BrandedTagListPage(station.curatedMixes, title: 'Curated Mixes',),
                    ),
                  ),
                }
        else
          {
            print(browserPage), // navigate to category page....
          },
      },
    );
  }
}

class _ContentCategoriesView extends StatelessWidget {
  _ContentCategoriesView({
    required this.onCategorySelected,
    this.selectedBrowserPage,
  });

  final String? selectedBrowserPage; // use for split wide pages
  final Function(String) onCategorySelected;
  final StationService station = StationService();

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.extraLightBackgroundGray,
      child: CustomScrollView(
        slivers: [
          //const CupertinoSliverNavigationBar(largeTitle: Text('Library')),
          SliverFillRemaining(
            child: CupertinoListSection.insetGrouped(
              header: const Text('Library'),
              children: [
                CupertinoListTile(
                  leading: Icon(
                    CupertinoIcons.music_albums,
                    weight: 900,
                    size: 24,
                  ),
                  title: Text('Shows'),
                  trailing: _buildTrailing(
                    station.defaultPrograms.length,
                    context,
                  ),
                  onTap: () => onCategorySelected('programs'),
                ),
                CupertinoListTile(
                  leading: Icon(CupertinoIcons.person, weight: 900, size: 24),
                  title: Text('Hosts'),
                  trailing: _buildTrailing(station.hosts.length, context),
                  onTap: () => onCategorySelected('hosts'),
                ),
                CupertinoListTile(
                  leading: Icon(
                    CupertinoIcons.music_note_list,
                    weight: 900,
                    size: 24,
                  ),
                  title: Text('Genres'),
                  trailing: _buildTrailing(station.genres.length, context),
                  onTap: () => onCategorySelected('genres'),
                ),
                CupertinoListTile(
                  leading: Icon(CupertinoIcons.tag, weight: 900, size: 24),
                  title: Text('Curated Mixes'),
                  trailing: _buildTrailing(
                    station.curatedMixes.length,
                    context,
                  ),
                  onTap: () => onCategorySelected('curated'),
                ),
                CupertinoListTile(
                  leading: Icon(
                    CupertinoIcons.calendar_today,
                    weight: 900,
                    size: 24,
                  ),
                  title: Text('Recents'),
                  trailing: _buildTrailing(station.recentMixes.length, context),
                  onTap: () => onCategorySelected('recents'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrailing(int count, BuildContext context) {
    final TextStyle style = CupertinoTheme.of(context).textTheme.textStyle
        .copyWith(color: CupertinoColors.systemGrey);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(count.toString(), style: style),
        CupertinoListTileChevron()
      ],
    );
  }
}
