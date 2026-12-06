import 'package:flutter_player/entities/sessions/instance.dart';

import '../entities/sessions/listener_item.dart';
import '../entities/sessions/profile_settings.dart';
import 'api/api_config.dart';
import 'api/resource_endpoint.dart';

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
    'linkCode': linkCode,
    'listenerItem': listenerItem?.toJson(),
    'settings': settings?.toJson(),
  };
}

class InstanceManager(ApiConfig apiConfig) extends ResourceEndpoint<Instance> {
  this
    : super(
        apiConfig,
        Instance.new,
        'instances',
        defaultIncludes: 'profile,tags,recents[host]',
      );

  /********** Instances *******************************************************/

  /// Fetch or create an instance
  ///
  /// Creates a new instance if instanceId is null, or else fetches the existing
  /// instance.
  Future<Instance?> fetchInstance(
    String stationId,
    String? instanceId, {
    String? sessionId,
    String? listenerId,
  }) async {
    var payload = InstanceApiPayload(stationId);
    payload.instanceId = instanceId;
    if (sessionId != null) {
      payload.sessionId = sessionId;
    }
    if (listenerId != null) {
      payload.listenerId = listenerId;
    }

    return putOne(payload.toJson());
  }

  /*********** Listeners ******************************************************/

  Future<Instance?> emailLink(
    String stationId,
    String instanceId,
    String email,
  ) {
    var payload = InstanceApiPayload(stationId);
    payload.instanceId = instanceId;
    payload.email = email;
    return postOne(payload.toJson(), prePath: 'email_link', includes: '');
  }

  Future<Instance?> verifyLink(
    String stationId,
    String instanceId,
    String code,
  ) {
    var payload = InstanceApiPayload(stationId);
    payload.instanceId = instanceId;
    payload.linkCode = code;
    return postOne(payload.toJson(), prePath: 'verify_link');
  }

  Future<Instance?> addListenerItem(
    String stationId,
    String instanceId,
    String? listenerId,
    ListenerItem item,
  ) {
    var payload = InstanceApiPayload(stationId);
    payload.instanceId = instanceId;
    payload.listenerId = listenerId;
    payload.listenerItem = item;
    return postOne(payload.toJson(), prePath: 'email_link', includes: '');
  }
}
