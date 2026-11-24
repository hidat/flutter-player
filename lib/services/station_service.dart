import 'package:flutter_player/entities/branded_tag.dart';
import 'package:flutter_player/entities/station.dart';
import 'package:flutter_player/resources/station_manager.dart';
import 'package:flutter_player/services/splixer_config.dart';

import '../entities/host.dart';
import '../entities/mix.dart';
import '../entities/program.dart';
import '../resources/api/api_config.dart';
import '../resources/api/resource_endpoint.dart';

/// Station Singleton Service
///
/// This service should be instantiated and loaded as part of program start up.
/// It provides all the default information for the station the app is for,
/// and is used to access/search the details for the different programs, shows,
/// and selectable mixes/content that are supported for the app.
class StationService {
  StationService._internal();

  var _isLoaded = false;
  var _isLoading = false;
  final _stationId = SplixerConfig().stationId;
  final _stationManager = StationManager(
    SplixerConfig().api,
    SplixerConfig().stationId,
  );
  Station? _station;
  List<Host>? _defaultHosts;
  List<Program>? _defaultPrograms;
  List<Mix>? _defaultMixes;
  List<Mix>? _recentMixes;
  List<Mix>? _featuredMixes;
  List<Mix>? _genres;
  List<BrandedTag>? _curatedMixes;

  // Singleton Factory
  static final StationService _instance = StationService._internal();
  factory StationService() {
    return _instance;
  }

  /********* Safe Getters *****************************************************/

  /// Safe StationId, will throw if the station hasn't been loaded already
  String get stationId {
    if (_isLoaded) {
      return _stationId;
    }
    throw StateError('Station service access before initialization');
  }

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

  List<BrandedTag> get curatedMixes {
    return _curatedMixes ?? [];
  }

  String get name {
    return _station?.name ?? 'Not loaded!';
  }

  String? get tagLine {
    return _station?.tagLine;
  }

  Future<void> load() async {
    if (! (_isLoaded || _isLoading)) {
      _isLoading = true;
      final station = await _stationManager.loadStation();
      if (station != null) {
        _station = station;
        _defaultHosts = station.hosts;
        _defaultPrograms = station.programs;
        _defaultMixes = station.mixes;
        _featuredMixes = station.featuredMixes;
        _recentMixes = station.recentMixes;
        _genres = station.genres;
        _curatedMixes = station.curatedMixes;
        _isLoaded = true;
        _isLoading = false;
      }
    }
  }

  /*********** Content Fetchers/Searching *************************************/
  final programsManager = _ProgramManager(SplixerConfig().api);
  final hostsManager = _HostManager(SplixerConfig().api);

  Future<Program?> getProgram(String uid, String? includes) async {
    var qp = {'station_id': uid};
    if (includes != null && includes.isNotEmpty) {
      qp['includes'] = includes;
    }

    return programsManager.getOne(uid, qp);
  }

}

class _ProgramManager(ApiConfig apiConfig, {defaultIncludes = 'host'})
    extends ResourceEndpoint<Program> {
  this : super(apiConfig, Program.new, 'programs');
}

class _HostManager(ApiConfig apiConfig) extends ResourceEndpoint<Host> {
  this : super(apiConfig, Host.new, 'hosts');
}