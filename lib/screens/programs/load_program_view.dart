import 'package:cupertino_ui/cupertino_ui.dart';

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
    return CupertinoPageScaffold(
      child: Center(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            return switch ((
            viewModel.isLoading,
            viewModel.program,
            viewModel.error,
            )) {
              (true, _, _) => const CupertinoActivityIndicator(),
              (_, _, final Object e) => Text('Error: $e'),
              (_, final program?, _) => ProgramShowPage(program),
              _ => const Text('Something went wrong!'),
            };
          },
        ),
      ),
    );
  }

}

class _LoadProgramViewModel extends ChangeNotifier {
  Program? program;
  var isLoading = false;
  Object? error;

  Future<Program?> fetch(String uid) async {
    var programService = StationService();
    isLoading = true;
    notifyListeners();
    try {
      program = await programService.getProgram(uid, 'host,mixes[program,default_mix]');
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
