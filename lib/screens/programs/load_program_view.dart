import 'package:cupertino_ui/cupertino_ui.dart';

import '../common/app_nav_bar.dart';
import 'program_show_page.dart';
import '../../services/station_service.dart';
import '../../entities/program.dart';

/// A transient view that initializes and loads the program information from the StationService.
class const LoadProgramView(final String uid, {super.key}) extends StatefulWidget {

  @override
  State<LoadProgramView> createState() => _LoadProgramViewState();
}

class _LoadProgramViewState extends State<LoadProgramView> {
  final _LoadProgramViewModel viewModel = _LoadProgramViewModel();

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
        viewModel.program,
        viewModel.error,
        )) {
          (true, _, _) => _placeholder(const CupertinoActivityIndicator()),
          (_, _, final Object e) => _placeholder(Text('Error: $e')),
          (_, final program?, _) => ProgramShowPage(program),
          _ => _placeholder(const Text('Something went wrong!')),
        };
      },
    );
  }

  /// A page with the app's nav bar (titled from the route, with a back
  /// button) around [child], for while the program loads or if it fails.
  Widget _placeholder(Widget child) {
    return CupertinoPageScaffold(
      navigationBar: appNavBar(),
      child: Center(child: child),
    );
  }

}

class _LoadProgramViewModel extends ChangeNotifier {
  Program? program;
  var isLoading = false;
  Object? error;

  Future<Program?> fetch(String uid) async {
    var stationService = StationService();
    isLoading = true;
    notifyListeners();
    try {
      program = await stationService.contentManager.getProgram(uid, 'host,mixes[program,default_mix]');
      error = null;
    } catch (e) {
      error = e;
      debugPrint('Error loading program: $e');
    }

    isLoading = false;
    notifyListeners();
    return program;
  }
}
