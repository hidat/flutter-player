import 'package:shared_preferences/shared_preferences.dart';

import '../entities/branded_tag.dart';
import '../entities/sessions/listener_profile.dart';
import '../entities/sessions/profile_settings.dart';
import '../entities/station.dart';
import '../entities/host.dart';
import '../entities/mix.dart';
import '../entities/program.dart';
import '../entities/sessions/instance.dart';
import '../entities/sessions/listener_item.dart';
import '../interfaces/splixer_types.dart';
import '../resources/instance_manager.dart';
import '../resources/api/api_config.dart';
import '../resources/api/resource_endpoint.dart';
import 'playback_service.dart';
import 'splixer_config.dart';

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
  String? _instanceId;
  String? _listenerId;
  ListenerProfile? _profile;
  ProfileSettings? _settings;
  List<ListenerItem>? _listenerItems;
  List<Mix>? _recentlyPlayed;

  final _stationManager = _StationManager(SplixerConfig().api);
  final _instanceManager = InstanceManager(SplixerConfig().api);

  Station? _station;
  List<Host>? _defaultHosts;
  List<Program>? _defaultPrograms;
  List<Mix>? _defaultMixes;
  List<Mix>? _recentMixes;
  List<Mix>? _featuredMixes;
  List<Mix>? _genres;
  List<BrandedTag>? _brandedTags;
  PlayerAutoPlayModes defaultAutoPlayMode =
      PlayerAutoPlayModes.nextBroadcast; //@TODO: initialize

  /********* Safe Getters *****************************************************/

  /// Safe StationId, will throw if the station hasn't been loaded already
  String get stationId {
    if (_isLoaded) {
      return _stationId;
    }
    throw StateError('Station service access before initialization');
  }

  String? get instanceId => _instanceId;

  String? get listenerId => _listenerId;

  ListenerProfile? get listenerProfile => _profile;

  List<ListenerItem>? get listenerItems => _listenerItems;

  ProfileSettings? get listenerSettings => _settings;

  List<Mix>? get recentlyPlayed => _recentlyPlayed;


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

  String get name {
    return _station?.name ?? 'Not loaded!';
  }

  String? get tagLine {
    return _station?.tagLine;
  }

  Future<bool> load() async {
    if (!(_isLoaded || _isLoading)) {
      _isLoading = true;
      try {
        // Lets try and pull instance/listener/session id's from local storage
        // NOTE: In development, not preserved across restarts as the browser port changes!
        final prefs = await SharedPreferences.getInstance();
        _instanceId = prefs.getString('instance_id');
        _listenerId = prefs.getString('listener_id');

        final station = await _stationManager.getOne(_stationId);
        if (station != null) {
          _station = station;
          _defaultHosts = station.hosts;
          _defaultPrograms = station.programs;
          _defaultMixes = station.mixes;
          _featuredMixes = station.featuredMixes;
          _recentMixes = station.recentMixes;
          _genres = station.genres;
          _brandedTags = station.curatedMixes;

          // Load/create instance
          Instance? instance;
          instance = await _instanceManager.fetchInstance(
            _stationId,
            _instanceId,
            listenerId: _listenerId,
          );
          if (instance != null) {
            await _loadInstance(instance);
          }
          if (_station != null && _instanceId != null) {
            // Need to set loaded before initializing the station service, as it access the station and instance services.
            _isLoaded = true;
            // Load session
            var playbackService = PlaybackService();
            await playbackService.load();
          }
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
    return _isLoaded;
  }

  /// Loads the given instance
  /// Also saves instances/listener/settings to preferences if they are new/updated
  Future<void> _loadInstance(Instance instance) async {
    var needToSaveInstance = (_instanceId == null);
    var needToSaveListener =
        (instance.listenerId != null &&
        (_listenerId == null || instance.listenerId != _listenerId));

    _instanceId = instance.uid;
    _listenerId = instance.listenerId;
    _listenerItems = instance.listenerItems;
    _recentlyPlayed = instance.recents;
    if (instance.profile != null) {
      _profile = instance.profile;
      _settings = instance.profile!.settings;
    }
    if (needToSaveInstance || needToSaveListener) {
      final prefs = await SharedPreferences.getInstance();
      if (needToSaveInstance) {
        prefs.setString('instance_id', instance.uid);
        print('New instance created: $_instanceId');
      }
      if (needToSaveListener) {
        _listenerId = instance.listenerId;
        prefs.setString('listener_id', _listenerId!);
        print('Listener saved: ${instance.listenerId!}');
      }
    } else {
      print('Loaded instance: $_instanceId');
      if (_listenerId != null) {
        print('Loaded listener: $_listenerId');
      }
    }
  }

  /*********** Listeners ******************************************************/

  /// Email Link
  ///
  /// Tells the API to send a one time code to the given email
  Future<bool> emailLink(String email) async {
    bool success = false;
    var payload = InstanceApiPayload(_stationId);
    payload.instanceId = _instanceId;
    payload.email = email;
    var newInstance = await _instanceManager.emailLink(payload);
    if (newInstance != null) {
      await _loadInstance(newInstance);
      success = true;
    }
    return success;
  }

  /// Verify Link
  ///
  /// Takes the OTP from the user and validates it with the API
  Future<bool> verifyLink(String code) async {
    bool success = false;
    var payload = InstanceApiPayload(_stationId);
    payload.instanceId = _instanceId;
    payload.linkCode = code;
    var newInstance = await _instanceManager.verifyLink(payload);
    if (newInstance != null) {
      if (newInstance.listenerId != null) {
        await _loadInstance(newInstance);
        return true;
      }
    }
    return success;
  }

  /// Add Listener Item
  ///
  /// Adds a listener item to the current instance/listener
  Future<bool> addListenerItem(String uid, String resourceType, {itemKlass='Like', String? tags}) async {
    bool success = false;
    ListenerItem item = ListenerItem('', 100);
    item.resourceUid = uid;
    item.resourceType = resourceType;
    item.itemKlass = itemKlass;
    item.tags = tags;
    var payload = InstanceApiPayload(_stationId);
    payload.instanceId = _instanceId;
    payload.listenerItem = item;
    var newInstance = await _instanceManager.addListenerItem(payload);
    if (newInstance != null) {
      await _loadInstance(newInstance);
      success = true;
    }
    return success;
  }

  /// Update Settings
  ///
  /// Updates the instance/listener settings
  Future<bool> updateSettings(ProfileSettings item) async {
    var success = false;
    var payload = InstanceApiPayload(_stationId);
    payload.instanceId = _instanceId;
    payload.listenerId = _listenerId;
    payload.settings = item;
    var newInstance = await _instanceManager.updateSettings(payload);
    if (newInstance != null) {
      await _loadInstance(newInstance);
      success = true;
    }
    return success;
  }

  /*********** Content Fetchers/Searching *************************************/
  // TODO: Move to ContentSearcher????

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

  final _programsManager = _ProgramManager(SplixerConfig().api);
  final _hostsManager = _HostManager(SplixerConfig().api);
  final _brandedTagsManager = _BrandedTagManager(SplixerConfig().api);
  final _mixManager = _MixManager(SplixerConfig().api);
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

// Think of this as the resource API Interface in Hui
class _StationManager(ApiConfig apiConfig)
    extends ResourceEndpoint<Station> {
  this
      : super(
    apiConfig,
    Station.new,
    'stations',
    defaultIncludes: 'hosts[default_mix],broadcast_programs[host,mix_count,last_show_mix,default_mix],genres[program],mix_categories,recent_mixes[program]',
  );
}