import 'package:flutter/cupertino.dart';
import 'package:flutter_player/entities/program.dart';

class const ProgramShowPage(final Program item, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      //backgroundColor: CupertinoColors.systemBackground,
      child: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(largeTitle: Text(item.safeName)),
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
                children: [],
              ),
              CupertinoListSection(
                header: const Text('Recent Shows On-Demand'),
                children: [],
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
          item.tagLine!,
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
}
