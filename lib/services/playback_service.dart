
import 'package:flutter_player/services/station_service.dart';

import '../entities/mix.dart';

class PlaybackService {
  // Singleton
  PlaybackService._internal();
  static final PlaybackService _instance = PlaybackService._internal();
  factory PlaybackService() {
    return _instance;
  }

  final _stationService = StationService();

  Future<bool> playMix(Mix mix) async {
    print('Starting playback of   ${mix.safeName}');
    return false;
  }
}