import 'package:flutter_player/entities/program.dart';
import 'package:flutter_player/entities/station.dart';
import 'package:flutter_player/resources/api/resource_endpoint.dart';

import '../entities/host.dart';
import 'api/api_config.dart';

// Think of this as the resource API Interface in Hui
class StationManager(
  ApiConfig apiConfig,
  final String stationId, {
  defaultIncludes = 'hosts[default_mix],broadcast_programs[host,mix_count,last_show_mix,default_mix],genres[program],mix_categories,recent_mixes[program]',
}) extends ResourceEndpoint<Station> {
  this : super(apiConfig, Station.new, 'stations');

  final programs = _ProgramManager(apiConfig);
  final hosts = _HostManager(apiConfig);

  Future<Station?> loadStation() async {
    return this.getOne(stationId, {'includes': defaultIncludes});
  }
}

class _ProgramManager(ApiConfig apiConfig, {defaultIncludes = 'host'})
    extends ResourceEndpoint<Program> {
  this : super(apiConfig, Program.new, 'programs');
}

class _HostManager(ApiConfig apiConfig) extends ResourceEndpoint<Host> {
  this : super(apiConfig, Host.new, 'hosts');
}
