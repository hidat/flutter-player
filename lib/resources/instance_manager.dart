
import 'package:flutter_player/entities/sessions/instance.dart';

import 'api/api_config.dart';
import 'api/resource_endpoint.dart';

class InstanceManager (ApiConfig apiConfig)
    extends ResourceEndpoint<Instance> {
  this
      : super(
    apiConfig,
    Instance.new,
    'instances',
    defaultIncludes: 'profile,tags,recents[host]',
  );

}