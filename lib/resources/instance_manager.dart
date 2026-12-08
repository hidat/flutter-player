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

  /// Sends OTP to given email address
  Future<Instance?> emailLink(InstanceApiPayload payload) {
    return postOne(payload.toJson(), prePath: 'email_link', includes: '');
  }

  /// Takes the OTP from the user and validates it with the API
  Future<Instance?> verifyLink(InstanceApiPayload payload) {
    return postOne(payload.toJson(), prePath: 'verify_link');
  }

  /// Adds a listener item to the current instance/listener
  Future<Instance?> addListenerItem(InstanceApiPayload payload) {
    return postOne(payload.toJson(), prePath: 'add_item', includes: '');
  }

  Future<Instance?> updateSettings(InstanceApiPayload payload) {
    return postOne(payload.toJson(), prePath: 'settings', includes: '');
  }

}
