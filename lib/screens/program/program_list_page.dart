import 'package:flutter/cupertino.dart';
import 'package:flutter_player/entities/program.dart';

class const ProgramListPage(
  final List<Program> items, {
  super.key,
  final String title = "Shows",
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.systemBackground,
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(largeTitle: Text(title)),
          //SliverList.list(children: _buildListItems()),
          SliverList.separated(
            itemCount: items.length,
            itemBuilder: (BuildContext context, int index) {
              var item = items[index];
              return CupertinoListTile(
                leading: Icon(
                  CupertinoIcons.music_albums,
                  weight: 900,
                  size: 24,
                ),
                title: Text(item.name ?? "Missing Name"),
                subtitle: item.tagLine?.isEmpty ?? true
                    ? null
                    : Text(item.tagLine ?? ''),
                trailing: CupertinoListTileChevron(),
              );
            },
            separatorBuilder: (BuildContext context, int index) {
              return Container(
                height: 0.5, // Hairline thickness typical on iOS
                margin: const EdgeInsetsDirectional.only(start: 20.0, end: 10.0),
                color: CupertinoColors.separator.resolveFrom(context),
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _buildListItems() {
    List<Widget> widgets = [];
    for (final item in items) {
      widgets.add(
        CupertinoListTile(
          leading: Icon(CupertinoIcons.music_albums, weight: 900, size: 24),
          title: Text(item.name ?? "Missing Name"),
          subtitle: item.tagLine?.isEmpty ?? true
              ? null
              : Text(item.tagLine ?? ''),
          trailing: CupertinoListTileChevron(),
        ),
      );
    }
    return widgets;
  }
}
