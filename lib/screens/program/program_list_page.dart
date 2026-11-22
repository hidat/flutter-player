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
              return SizedBox(
                height: 1.0,
                width: double.infinity,
                child: ColoredBox(color: Color(0xFF000000)),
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
