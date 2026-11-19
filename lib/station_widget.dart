import 'package:flutter/material.dart';
import 'package:flutter_player/entities/station.dart';
import 'package:flutter_player/services/station_service.dart';

class StationWidget extends StatelessWidget {
  const StationWidget({super.key, required this.station});

  final StationService station;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        spacing: 10,
        children: [
          const Text('Welcome To'),
          Text(station.name),
          Text(station.tagLine ?? ''),
          Text("Programs: ${station.defaultPrograms.length}"),
          Text("Hosts: ${station.hosts.length}"),
          Text("Available Mixes: ${station.defaultMixes.length}"),
          Text("Available Featured Mixes: ${station.featuredMixes.length}"),
          Text("Available Recent Mixes: ${station.recentMixes.length}"),
          Text("Available Genres: ${station.genres.length}"),

        ],
      ),
    );
  }
}
