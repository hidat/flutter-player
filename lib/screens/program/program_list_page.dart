import 'package:flutter/cupertino.dart';
import 'package:flutter_player/entities/program.dart';
import 'package:flutter_player/screens/program/load_program_view.dart';
import 'package:flutter_player/screens/program/program_show_page.dart';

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
                leading: _buildLeading(item),
                title: Text(item.name ?? "Missing Name"),
                subtitle: item.tagLine?.isEmpty ?? true
                    ? null
                    : Text(item.tagLine ?? ''),
                trailing: CupertinoListTileChevron(),
                onTap: () => Navigator.of(context).push(
                  CupertinoPageRoute(
                      title: item.safeName,
                      builder: (context) => LoadProgramView(item.uid)
                  )
                )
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

  /// The program's image if it has one, otherwise the default icon.
  /// The icon also shows while the image loads, and if it fails to load.
  Widget _buildLeading(Program item) {
    const fallback = Icon(CupertinoIcons.music_albums, weight: 900, size: 24);
    final imageUrl = item.imageUrl;
    if (imageUrl == null || imageUrl.isEmpty) {
      return fallback;
    }
    // Fill the tile's whole leading slot, cropping to a square.
    return SizedBox.square(
      dimension: 28,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) =>
              wasSynchronouslyLoaded || frame != null
              ? child
              : const Center(child: fallback),
          errorBuilder: (context, error, stackTrace) =>
              const Center(child: fallback),
        ),
      ),
    );
  }
}
