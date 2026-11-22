import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter_player/services/station_service.dart';
import 'package:flutter_player/screens/station/station_landing_page.dart';

/// A transient view that initializes and loads the station information into the StationService.
/// Basically acts as a 'guard' to make sure the station is loaded.
/// TODO: Also load the instance at the same time!
class LoadStationView extends StatefulWidget {
  const LoadStationView({super.key});

  @override
  State<StatefulWidget> createState() => _LoadStationViewState();
}

class _LoadStationViewState extends State<LoadStationView> {
  final _LoadStationViewModel viewModel = _LoadStationViewModel();

  @override
  void initState() {
    super.initState();
    viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
          middle: const Text('KEXP Extended Archive')),
      child: Center(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            return switch ((
              viewModel.isLoading,
              viewModel.stationService,
              viewModel.error,
            )) {
              (true, _, _) => const CupertinoActivityIndicator(),
              (_, _, final Exception e) => Text('Error: $e'),
              (_, final station, _) => StationLandingPage(),
              _ => const Text('Something went wrong!'),
            };
          },
        ),
      ),
    );
  }

}

class _LoadStationViewModel extends ChangeNotifier {
  var stationService = StationService();
  var isLoading = false;
  Exception? error;

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    try {
      await stationService.load();
      print('Station loaded: ${stationService.name}');
      error = null;
    } on HttpException catch (e) {
      error = e;
      print('Error loading station: ${e.message}');
    }

    isLoading = false;
    notifyListeners();
  }
}
