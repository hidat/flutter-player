import 'package:flutter_player/entities/branded_tag.dart';
import 'package:flutter_player/entities/station.dart';
import 'package:flutter_player/interfaces/splixer_types.dart';
import 'package:flutter_player/resources/station_manager.dart';
import 'package:flutter_player/services/instance_service.dart';
import 'package:flutter_player/services/playback_service.dart';
import 'package:flutter_player/services/splixer_config.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  // Singleton Factory
  StationService._internal();
  static final StationService _singleton = StationService._internal();
  factory StationService() {
    return _singleton;
  }

  var _isLoaded = false;
  var _isLoading = false;
  final _stationId = SplixerConfig().stationId;
  final _stationManager = StationManager(
    SplixerConfig().api,
  );
  Station? _station;
  List<Host>? _defaultHosts;
  List<Program>? _defaultPrograms;
  List<Mix>? _defaultMixes;
  List<Mix>? _recentMixes;
  List<Mix>? _featuredMixes;
  List<Mix>? _genres;
  List<BrandedTag>? _curatedMixes;
  PlayerAutoPlayModes defaultAutoPlayMode = PlayerAutoPlayModes.nextBroadcast;   //@TODO: initialize

  /********* Safe Getters *****************************************************/

  /// Safe StationId, will throw if the station hasn't been loaded already
  String get stationId {
    if (_isLoaded) {
      return _stationId;
    }
    throw StateError('Station service access before initialization');
  }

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
      try {
        // Lets try and pull instance/listener/session id's from local storage
        // NOTE: In development, not preserved across restarts as the browser port changes!
        final prefs = await SharedPreferences.getInstance();
        var instanceId = prefs.getString('instance_id');
        var listenerId = prefs.getString('listener_id');

        final station = await _stationManager.getOne(_stationId);
        if (station != null) {
          _station = station;
          _defaultHosts = station.hosts;
          _defaultPrograms = station.programs;
          _defaultMixes = station.mixes;
          _featuredMixes = station.featuredMixes;
          _recentMixes = station.recentMixes;
          _genres = station.genres;
          _curatedMixes = station.curatedMixes;

          // Load/create instance
          var instanceService = InstanceService();
          var instanceLoaded = false;
          if (instanceId != null) {
            print('Loading instance: $instanceId');
            instanceLoaded = await instanceService.loadInstance(instanceId, listenerId: listenerId);
          } else {
            instanceLoaded = await instanceService.createInstance();
          }
          if (instanceLoaded) {
            if (instanceService.instanceId != null && (instanceId == null || instanceId != instanceService.instanceId)) {
              prefs.setString('instance_id', instanceService.instanceId!);
              print('New instance: ${instanceService.instanceId}');
            }
            if (instanceService.listenerId != null && (listenerId == null || listenerId != instanceService.listenerId)) {
              prefs.setString('listener_id', instanceService.listenerId!);
            }
          }
          // Need to set loaded before initializing the station service, as it access the station and instance services.
          _isLoaded = true;
          // Load session
          var playbackService = PlaybackService();
          await playbackService.load();
        }
      } catch (_) {
        // _isLoaded may already be set if the playback service failed, so
        // clear it to let a later call retry from the start.
        _isLoaded = false;
        rethrow;
      } finally {
        _isLoading = false;
      }
    }
  }

  /*********** Content Fetchers/Searching *************************************/

  final _programsManager = _ProgramManager(SplixerConfig().api);
  final _hostsManager = _HostManager(SplixerConfig().api);
  final _brandedTagsManager = _BrandedTagManager(SplixerConfig().api);
  final _mixManager = _MixManager(SplixerConfig().api);

  /// Get a single program from the API
  Future<Program?> getProgram(String uid, String? includes) async {
    var qp = {'station_id': stationId};
    return _programsManager.getOne(uid, queryParams: qp, includes: includes);
  }

  /// Get a single host from the API.
  Future<Host?> getHost(String uid, String? includes) async {
    var qp = {'station_id': stationId};
    return _hostsManager.getOne(uid, queryParams: qp, includes: includes);
  }

  Future<BrandedTag?> getBrandedTag(String uid, String? includes) async {
    var qp = {'station_id': stationId};
    return _brandedTagsManager.getOne(uid, queryParams: qp, includes: includes);
  }

}

class _ProgramManager(ApiConfig apiConfig, {super.defaultIncludes = 'host'})
    extends ResourceEndpoint<Program> {
  this : super(apiConfig, Program.new, 'programs');
}

class _HostManager(ApiConfig apiConfig) extends ResourceEndpoint<Host> {
  this : super(apiConfig, Host.new, 'hosts');
}

class _BrandedTagManager(ApiConfig apiConfig) extends ResourceEndpoint<BrandedTag> {
  this : super(apiConfig, BrandedTag.new, 'branded_tags');
}

class _MixManager(ApiConfig apiConfig) extends ResourceEndpoint<Mix> {
  this : super(apiConfig, Mix.new, 'mixes');
}
