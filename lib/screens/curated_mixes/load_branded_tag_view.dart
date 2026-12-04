import 'package:cupertino_ui/cupertino_ui.dart';

import '../../entities/branded_tag.dart';
import '../common/app_nav_bar.dart';
import '../../services/station_service.dart';
import '../../entities/host.dart';
import 'branded_tag_show_page.dart';

/// A transient view that initializes and loads the host information from the StationService.
class const LoadBrandedTagView(final String uid, {super.key}) extends StatefulWidget {

  @override
  State<LoadBrandedTagView> createState() => _LoadBrandedTagViewState();
}

class _LoadBrandedTagViewState extends State<LoadBrandedTagView> {
  final _LoadBrandedTagViewModel viewModel = _LoadBrandedTagViewModel();

  @override
  void initState() {
    super.initState();
    viewModel.fetch(widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        return switch ((
        viewModel.isLoading,
        viewModel.host,
        viewModel.error,
        )) {
          (true, _, _) => _placeholder(const CupertinoActivityIndicator()),
          (_, _, final Object e) => _placeholder(Text('Error: $e')),
          (_, final host?, _) => BrandedTagShowPage(host),
          _ => _placeholder(const Text('Something went wrong!')),
        };
      },
    );
  }

  /// A page with the app's nav bar (titled from the route, with a back
  /// button) around [child], for while the host loads or if it fails.
  Widget _placeholder(Widget child) {
    return CupertinoPageScaffold(
      navigationBar: appNavBar(),
      child: Center(child: child),
    );
  }

}

class _LoadBrandedTagViewModel extends ChangeNotifier {
  BrandedTag? host;
  var isLoading = false;
  Object? error;

  Future<BrandedTag?> fetch(String uid) async {
    var stationService = StationService();
    isLoading = true;
    notifyListeners();
    try {
      host = await stationService.getBrandedTag(uid, 'mixes[program,host]');
      error = null;
    } catch (e) {
      error = e;
      debugPrint('Error loading host: $e');
    }

    isLoading = false;
    notifyListeners();
    return host;
  }
}
