
import 'package:flutter_player/services/splixer_config.dart';

import '../resources/instance_manager.dart';

class InstanceService {
  // Singleton Factory
  InstanceService._internal();
  static final InstanceService _instance = InstanceService._internal();
  factory InstanceService() {
    return _instance;
  }

  var _isLoaded = false;
  var _isLoading = false;
  final _instanceId = SplixerConfig().stationId;
  final _instanceManager = InstanceManager(
    SplixerConfig().api,
    SplixerConfig().stationId,
  );
}