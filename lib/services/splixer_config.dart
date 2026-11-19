import 'package:flutter_player/resources/api/api_config.dart';

/// Singleton holding the current Splixer config.
/// Can this be a constant?
/// This will eventually be loaded from some sort of config store???
class SplixerConfig {
  SplixerConfig._internal();

  final api = ApiConfig('player-api.tkatlabs.com', rootPath: ['player_api', 'v3']);
  final stationId = '30b07b51-7513-4a42-b6b5-ed783b270d0b';


  static final SplixerConfig _instance = SplixerConfig._internal();

  factory SplixerConfig() {
    return _instance;
  }
}