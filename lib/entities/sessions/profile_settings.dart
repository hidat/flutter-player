//@TODO: Add enums

class ProfileSettings({
  final String? theme,
  final String? outOfContentMode,
  final String? mixStartedMode
}) {
  factory ProfileSettings.fromJson(Map<String, Object?> json) {
    var theme = json['theme'] as String?;
    var outOfContentMode = json['outOfContentMode'] as String?;  //camelcase?
    var mixStartedMode = json['mixStartedMode'] as String?;
    return ProfileSettings(theme:theme, outOfContentMode: outOfContentMode, mixStartedMode:mixStartedMode);
  }

  Map<String, Object?> toJson() => {
    'theme': theme,
    'outOfContentMode': outOfContentMode,
    'mixStartedMode': mixStartedMode,
  };
}