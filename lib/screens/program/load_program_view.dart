import 'dart:io';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_player/screens/program/program_show_page.dart';
import 'package:flutter_player/services/station_service.dart';

import '../../entities/program.dart';

/// A transient view that initializes and loads the program information from the StationService.
class LoadProgramView(final String uid, {super.key}) extends StatefulWidget {

  @override
  State<StatefulWidget> createState() => _LoadProgramViewState(uid);
}

class _LoadProgramViewState(final String uid) extends State<LoadProgramView> {
  final _LoadProgramViewModel viewModel = _LoadProgramViewModel();

  @override
  void initState() {
    super.initState();
    viewModel.fetch(uid);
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
              (_, _, final Exception e) => Text('Error: $e'),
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
  Exception? error;

  Future<Program?> fetch(String uid) async {
    var programService = StationService();
    isLoading = true;
    notifyListeners();
    try {
      program = await programService.getProgram(uid, 'host,mixes[program,default_mix]');
      error = null;
    } on HttpException catch (e) {
      error = e;
      print('Error loading program: ${e.message}');
    }

    isLoading = false;
    notifyListeners();
    return program;
  }
}
