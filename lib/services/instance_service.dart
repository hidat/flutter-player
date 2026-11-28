
import 'package:flutter_player/entities/sessions/listener_item.dart';
import 'package:flutter_player/entities/sessions/listener_profile.dart';
import 'package:flutter_player/services/splixer_config.dart';

import '../entities/sessions/instance.dart';
import '../resources/instance_manager.dart';

class InstanceService {
  final _stationId = SplixerConfig().stationId;

  // Singleton Factory
  InstanceService._internal();
  static final InstanceService _singleton = InstanceService._internal();
  factory InstanceService() {
    return _singleton;
  }

  var _isLoaded = false;
  var _isLoading = false;
  final _instanceManager = InstanceManager(
    SplixerConfig().api
  );

  String? _instanceId;
  String? _listenerId;
  ListenerProfile? _profile;
  List<ListenerItem>? _listenerItems;

  /// Loads an existing instance
  Future<bool> loadInstance(String? instanceId, {String? sessionId, String? listenerId, String? linkCode}) async {
    var canLoad = _isLoading;
    var payload = {
      'stationId': _stationId,
    };
    if (instanceId != null) {
      payload['instanceId'] = instanceId;
      canLoad = true;
    }
    if (sessionId != null) {
      payload['sessionId'] = sessionId;
      canLoad = true;
    }
    if (listenerId != null) {
      payload['listenerId'] = listenerId;
      canLoad = true;
    }
    if (linkCode != null) {
      payload['linkCode'] = linkCode;
      canLoad = true;
    }

    if (canLoad) {
      _isLoading = true;
      _isLoaded = false;
      var instance = await _instanceManager.putOne(payload);
      if (instance != null) {
        _isLoaded = _loadService(instance);
      }
      _isLoading = false;
    }
    return _isLoaded;
  }

  /// Creates a new instance
  ///
  /// This is still a put to the instances endpoint, just with a smaller payload.
  /// Yes, I am wondering why I have these as two separate calls also...
  Future<bool> createInstance() async {
    var payload = {
      'stationId': _stationId,
    };
    if (!_isLoading) {
      _isLoading = true;
      _isLoaded = false;
      var instance = await _instanceManager.putOne(payload);
      if (instance != null) {
        _isLoaded = _loadService(instance);
      }
      _isLoading = false;
    }
    return _isLoaded;
  }

  /// Loads the instance into the service
  bool _loadService(Instance instance) {
    _instanceId = instance.uid;
    _listenerId = instance.listenerId;
    _listenerItems = instance.listenerItems;
    if (instance.profile != null) {
      _profile = instance.profile;
    }
    return true;
  }

  String? get instanceId {
    return _instanceId;
  }

  String? get listenerId {
    return _listenerId;
  }

}