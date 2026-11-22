import 'package:flutter_player/entities/station.dart';
import 'package:flutter_player/resources/api/resource_endpoint.dart';

import 'api/api_config.dart';

// Think of this as the resource API Interface in Hui
class StationManager(ApiConfig apiConfig, final String stationId, {
  var String defaultIncludes = 'hosts[default_mix],broadcast_programs[host,mix_count,last_show_mix,default_mix],genres[program],mix_categories,recent_mixes[program]'
}) extends ResourceEndpoint<Station> {
  this: super( apiConfig, Station.new, 'stations');

  Future<Station?> loadStation() async {
    return this.getOne(
        stationId,
        {
          'includes': defaultIncludes
        });
  }

}