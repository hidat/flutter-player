import 'package:cupertino_ui/cupertino_ui.dart';

import '../../entities/mix.dart';
import '../common/app_nav_bar.dart';
import '../mix/mix_list_view.dart';

class const RecentMixesPage(
  final List<Mix> mixes, {
  super.key,
  final String title = "Recent Shows",
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      child: CustomScrollView(
        slivers: [
          appSliverNavBar(largeTitle: Text(title)),
          SliverList.separated(
            itemCount: mixes.length,
            itemBuilder: (BuildContext context, int index) {
              var item = mixes[index];
              return MixListView(item);
            },
            separatorBuilder: (BuildContext context, int index) {
              return Container(
                height: 0.5, // Hairline thickness typical on iOS
                margin: const EdgeInsetsDirectional.only(
                  start: 20.0,
                  end: 10.0,
                ),
                color: CupertinoColors.separator.resolveFrom(context),
              );
            },
          ),
        ],
      ),
    );
  }

  List<Widget> _mixList() {
    List<Widget> widgets = [];
    for (var mix in mixes) {
      widgets.add(MixListView(mix));
    }
    return widgets;
  }
}
