
import '../entities/branded_tag.dart';
import '../entities/host.dart';
import '../entities/mix.dart';
import '../entities/program.dart';
import '../entities/station.dart';
import 'api/api_config.dart';
import 'api/resource_endpoint.dart';

class ContentManager(final String stationId, final ApiConfig apiConfig) {

  final _programsManager = _ProgramManager(apiConfig);
  final _hostsManager = _HostManager(apiConfig);
  final _brandedTagsManager = _BrandedTagManager(apiConfig);
  final _mixManager = _MixManager(apiConfig);

  List<Host>? _defaultHosts;
  List<Program>? _defaultPrograms;
  List<Mix>? _defaultMixes;
  List<Mix>? _recentMixes;
  List<Mix>? _featuredMixes;
  List<Mix>? _genres;
  List<BrandedTag>? _brandedTags;

  /// Load Station Defaults
  ///
  /// Loads the default hosts/program/mixes returned by the station api call
  loadStation(Station station) {
    _defaultHosts = station.hosts;
    _defaultPrograms = station.programs;
    _defaultMixes = station.mixes;
    _featuredMixes = station.featuredMixes;
    _recentMixes = station.recentMixes;
    _genres = station.genres;
    _brandedTags = station.curatedMixes;
  }

  /*********** Defaults Getters ***********************************************/

  /// Returns all the station's hosts
  List<Host> get hosts {
    return _defaultHosts ?? [];
  }

  List<Program> get defaultPrograms {
    return _defaultPrograms ?? [];
  }

  List<Mix> get defaultMixes {
    return _defaultMixes ?? [];
  }

  List<Mix> get recentMixes {
    return _recentMixes ?? [];
  }

  List<Mix> get featuredMixes {
    return _featuredMixes ?? [];
  }

  List<Mix> get genres {
    return _genres ?? [];
  }

  List<BrandedTag> get brandedTags {
    return _brandedTags ?? [];
  }

  /*********** Content Fetchers/Searching *************************************/

  /// Get a single program from the API
  Future<Program?> getProgram(String uid, String? includes) {
    var qp = {'station_id': stationId};
    return _programsManager.getOne(uid, queryParams: qp, includes: includes);
  }

  /// Get a single host from the API.
  Future<Host?> getHost(String uid, String? includes) {
    var qp = {'station_id': stationId};
    return _hostsManager.getOne(uid, queryParams: qp, includes: includes);
  }

  /// Get a single branded tag from the API
  Future<BrandedTag?> getBrandedTag(String uid, String? includes) {
    var qp = {'station_id': stationId};
    return _brandedTagsManager.getOne(uid, queryParams: qp, includes: includes);
  }

  /// Get a single host from the API.
  Future<Mix?> getMix(String uid, String? includes) {
    var qp = {'station_id': stationId};
    return _mixManager.getOne(uid, queryParams: qp, includes: includes);
  }

/*
  Future<List<Mix>> findMixes(Map<String, Object?> query, String? includes) async {
    return _mixManager.getMany(query, includes: includes);
  }*/

}


/********** Resource Managers *************************************************/

/// Programs Endpoint
class _ProgramManager(ApiConfig apiConfig) extends ResourceEndpoint<Program> {
  this : super(apiConfig, Program.new, 'programs', defaultIncludes: 'host');
}

/// Hosts endpoint
class _HostManager(ApiConfig apiConfig) extends ResourceEndpoint<Host> {
  this : super(apiConfig, Host.new, 'hosts');
}

/// Branded Tags endpoint (needs API implementation...)
class _BrandedTagManager(ApiConfig apiConfig)
    extends ResourceEndpoint<BrandedTag> {
  this : super(apiConfig, BrandedTag.new, 'branded_tags');
}

/// Mixes endpoint
class _MixManager(ApiConfig apiConfig) extends ResourceEndpoint<Mix> {
  this : super(apiConfig, Mix.new, 'mixes');
}
