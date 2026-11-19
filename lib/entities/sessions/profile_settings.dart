//@TODO: Add enums

class ProfileSettings({
  String? theme,
  String? outOfContentMode,
  String? mixStartedMode
}) {
  factory ProfileSettings.fromJson(Map<String, Object?> json) {
    var theme = json['theme'] as String?;
    var outOfContentMode = json['outOfContentMode'] as String?;  //camelcase?
    var mixStartedMode = json['mixStartedMode'] as String?;
    return ProfileSettings(theme:theme, outOfContentMode: outOfContentMode, mixStartedMode:mixStartedMode);
  }
}