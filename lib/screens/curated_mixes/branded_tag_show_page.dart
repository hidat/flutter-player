import 'package:cupertino_ui/cupertino_ui.dart';
import '../../entities/branded_tag.dart';
import '../common/app_nav_bar.dart';
import 'package:flutter_player/screens/mix/mix_list_view.dart';

class const BrandedTagShowPage(final BrandedTag item, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          appSliverNavBar(largeTitle: Text(item.safeName)),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsetsGeometry.fromSTEB(10, 4, 10, 10),
              child: Column(children: _itemDetails()),
            ),
          ),
          SliverList.list(
            children: [
              CupertinoListSection(
                header: const Text('Endless Mixes'),
                children: _itemMixes(),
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
