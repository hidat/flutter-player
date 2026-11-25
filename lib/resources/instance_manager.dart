
import 'package:flutter_player/entities/sessions/instance.dart';

import 'api/api_config.dart';
import 'api/resource_endpoint.dart';

class InstanceManager (ApiConfig apiConfig, final String stationId)
    extends ResourceEndpoint<Instance> {
  this
      : super(
    apiConfig,
    Instance.new,
    'instances',
    defaultIncludes: 'profile,tags,recents[host]',
  );
  
  Future<Instance?> loadInstance(String stationId, String? instanceId, String? sessionId, String? listenerId, String? linkCode) async {
    var canLoad = false;
    var payload = {
      'stationId': stationId,
      'includes': defaultIncludes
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

    }
  }

}