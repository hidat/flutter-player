import 'package:flutter/material.dart';
import 'package:flutter_player/entities/station.dart';
import 'package:flutter_player/services/station_service.dart';
import 'package:flutter_player/station_widget.dart';

class StationPage extends StatelessWidget {
  const StationPage({
    super.key,
    required this.station,
  });

  final StationService station;

  @override
  Widget build(BuildContext context) {
    return Center(
        child: StationWidget(station: station)
    );
  }
}