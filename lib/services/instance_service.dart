import 'package:flutter_player/entities/sessions/listener_item.dart';
import 'package:flutter_player/entities/sessions/listener_profile.dart';
import 'package:flutter_player/services/splixer_config.dart';

import '../entities/sessions/instance.dart';
import '../entities/sessions/profile_settings.dart';
import '../resources/instance_manager.dart';

 ///Used to post/put between player and instance controller.
 ///This covers creating/fetching instances, tags, links, and most other thing in the instance controller
class InstanceApiPayload(final String stationId) {
  String? instanceId;
  String? listenerId;
  String? sessionId;

  ListenerItem? listenerItem;
  ProfileSettings? settings;

  // For linking listener
  String? email;
  String? linkCode;

  Map<String, Object?> toJson() => {
    'stationId': stationId,
    'instanceId': instanceId,
    'listenerId': listenerId,
    'sessionId': sessionId,
    'email': email,
    'linkCode': linkCode
  };
}

/// Instance Service
///
/// Singleton service used to manage instances and listeners.
/// An instance defines a single 'instance' of the application in a browser or app.
/// This allows us to track how many people are coming to the site.
/// A listener extends this by tying one or more instances to an email address.
/// Instances can easily disapear with browser updates and clearing of the cache,
/// and apps can be reloaded, removing previous instance data, so allowing the
/// user to tie their stuff to an email allows us to save it across browsers and apps
/// and allows the user to reload it when they go someplace new.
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
  final _instanceManager = InstanceManager(SplixerConfig().api);

  String? _instanceId;
  String? _listenerId;
  ListenerProfile? _profile;
  List<ListenerItem>? _listenerItems;

  ListenerProfile? get listenerProfile => _profile;

  List<ListenerItem>? get listenerItems => _listenerItems;

  /// Loads an existing instance
  Future<bool> loadInstance(
    String? instanceId, {
    String? sessionId,
    String? listenerId,
    String? linkCode,
  }) async {
    var canLoad = _isLoading;
    var payload = InstanceApiPayload(_stationId);
    if (instanceId != null) {
      payload.instanceId = instanceId;
      canLoad = true;
    }
    if (sessionId != null) {
      payload.sessionId = sessionId;
      canLoad = true;
    }
    if (listenerId != null) {
      payload.listenerId = listenerId;
      canLoad = true;
    }
    if (linkCode != null) {
      payload.linkCode = linkCode;
      canLoad = true;
    }

    if (canLoad) {
      _isLoading = true;
      _isLoaded = false;
      var instance = await _instanceManager.putOne(payload.toJson());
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
    var payload = {'stationId': _stationId};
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

  /*********** Listeners ******************************************************/

  Future<bool> emailLink(String email) async {
    bool success = false;
    var payload = InstanceApiPayload(_stationId);
    payload.instanceId = _instanceId;
    payload.email = email;
    var newInstance = await _instanceManager.postOne(payload.toJson(), prePath: 'email_link', includes: '');
    if (newInstance != null) {
      _loadService(newInstance);
      success = true;
    }
    return success;
  }

  Future<bool> verifyLink(String code) async {
    bool success = false;
    var payload = InstanceApiPayload(_stationId);
    payload.instanceId = _instanceId;
    payload.linkCode = code;
    var newInstance = await _instanceManager.postOne(payload.toJson(), prePath: 'verify_link');
    if (newInstance != null) {
      if (newInstance.listenerId != null) {
        _loadService(newInstance);
        //@TODO: Save new listener id
        return true;
      }
    }
    return success;
  }

}
