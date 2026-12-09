import 'package:cupertino_ui/cupertino_ui.dart';
import '../common/app_nav_bar.dart';
import '../common/listener_item_button.dart';
import 'package:flutter_player/interfaces/splixer_resource_types.dart';
import 'package:flutter_player/entities/program.dart';
import 'package:flutter_player/screens/mix/mix_list_view.dart';

class const ProgramShowPage(final Program item, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      //backgroundColor: CupertinoColors.systemBackground,
      child: CustomScrollView(
        slivers: [
          appSliverNavBar(largeTitle: Text(item.safeName)),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsetsGeometry.fromSTEB(10, 4, 10, 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _itemDetails(),
                    ),
                  ),
                  ListenerItemButton(item.uid, SplixerResourceTypes.program),
                ],
              ),
            ),
          ),
          SliverList.list(
            children: [
              CupertinoListSection(
                header: const Text('Endless Mixes'),
                children: _itemMixes(),
              ),
              CupertinoListSection(
                header: const Text('Recent Shows On-Demand'),
                children: _itemArchives(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _itemDetails() {
    List<Widget> widgets = [];
    if (item.tagLine != null && item.tagLine!.isNotEmpty) {
      widgets.add(
        Text(
          item.safeTagLine,
          textAlign: TextAlign.left,
          maxLines: 2,
          style: TextStyle(fontSize: 14),
        ),
      );
    }
    if (item.description != null && item.description!.isNotEmpty) {
      widgets.add(Text(item.description!, textAlign: TextAlign.left));
    }
    return widgets;
  }

  List<Widget> _itemArchives() {
    List<Widget> widgets = [];
    final iMixes = item.mixes;
    if (iMixes != null && iMixes.isNotEmpty) {
      for (var mix in iMixes) {
        if (mix.isBroadcastArchive) {
          widgets.add(MixListView(mix));
        }
      }
    }
    return widgets;
  }

  List<Widget> _itemMixes() {
    List<Widget> widgets = [];
    final iMixes = item.mixes;
    if (iMixes != null && iMixes.isNotEmpty) {
      for (var mix in iMixes) {
        if (!mix.isBroadcastArchive) {
          widgets.add(MixListView(mix));
        }
      }
    }
    return widgets;
  }

}
