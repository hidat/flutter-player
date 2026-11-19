import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_player/entities/station.dart';
import 'package:flutter_player/resources/station_manager.dart';
import 'package:flutter_player/services/station_service.dart';
import 'package:flutter_player/station_page.dart';

class StationView extends StatefulWidget {
  const StationView({super.key});

  @override
  State<StatefulWidget> createState() => _StationViewState();
}

class _StationViewState extends State<StationView> {
  final StationViewModel viewModel = StationViewModel();

  @override
  void initState() {
    super.initState();
    viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Splixer Station Loader')),
      body: Center(
        child: ListenableBuilder(
          listenable: viewModel,
          builder: (context, _) {
            return switch ((
              viewModel.isLoading,
              viewModel.station,
              viewModel.error,
            )) {
              (true, _, _) => const CircularProgressIndicator(),
              (_, _, final Exception e) => Text('Error: $e'),
              (_, final station, _) => StationPage(station: station),
              _ => const Text('Something went wrong!'),
            };
          },
        ),
      ),
    );
  }

}

class StationViewModel extends ChangeNotifier {
  var station = StationService();
  var isLoading = false;
  Exception? error;

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    try {
      await station.load();
      print('Station loaded: ${station.name}');
      error = null;
    } on HttpException catch (e) {
      error = e;
      print('Error loading station: ${e.message}');
    }

    isLoading = false;
    notifyListeners();
  }
}
