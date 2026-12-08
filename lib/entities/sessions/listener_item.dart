import 'package:flutter_player/entities/banded_entity.dart';
import 'package:flutter_player/entities/branded_tag.dart';
import 'package:flutter_player/interfaces/splixer_resource_types.dart';

import '../../resources/api/resource.dart';
import '../player_entity.dart';

import '../program.dart';
import '../host.dart';
import '../mix.dart';
import '../show.dart';
import 'media_title.dart';

class ListenerItem (super.uid,
    super.status, {
      var String? resourceType,
      var String? resourceUid,
      var String? externalContentUrl,
      var String? itemKlass,
      var String? tags,
      var Map<String, Object?>? itemAttributes,
      var int? count,
      var int? subscriptionStatus,
      var int? reviewStatus,
      var DateTime? reviewedOn,
      var DateTime? createdAt,
      var Object? resource,
    }) extends PlayerEntity {
  String? _resourceName;
  String? _resourceTagLine;
  String? _resourceDescription;

  String? get resourceName => _resourceName;
  String? get resourceTagLine => _resourceTagLine;
  String? get resourceDescription => _resourceDescription;

  factory ListenerItem.fromJson(Map<String, Object?> json) {
    var uid = json['id'] as String?;
    var status = json['status'] as int?;

    if (uid != null) {
      var item = ListenerItem(uid, status);
      return item.loadFromJson(json);
    }
    throw FormatException('Unable to parse ListenerItem');
  }

  @override
  ListenerItem loadFromJson(Map<String, Object?> json) {
    resourceType = json['resource_type'] as String?;
    resourceUid = json['resource_uid'] as String?;
    externalContentUrl = json['external_content_url'] as String?;
    itemKlass = json['item_klass'] as String?;
    tags = json['tags'] as String?;
    itemAttributes = json['item_attributes'] as Map<String, Object?>?;
    count = json['count'] as int?;
    subscriptionStatus = json['subscription_status'] as int?;
    reviewStatus = json['review_status'] as int?;
    reviewedOn = ApiResource.parseDate(json['reviewed_on']);
    createdAt = ApiResource.parseDate(json['created_at']);

    // This feels like it should be a separate helper class....
    var jResource = json['_resource'] as Map<String, Object?>?;
    if (jResource != null && resourceType != null) {
      BrandedEntity? bItem;
      switch (resourceType) {
        case SplixerResourceTypes.mix:
          bItem = Mix.fromJson(jResource);
        case SplixerResourceTypes.program:
          bItem = Program.fromJson(jResource);
        case SplixerResourceTypes.host:
          bItem = Host.fromJson(jResource);
        case SplixerResourceTypes.show:
          bItem = Show.fromJson(jResource);
        case SplixerResourceTypes.mediaTitle:
          var title = MediaTitle.fromJson(jResource);
          var content = title.content;
          if (content != null) {
            _resourceName = content.name;
            _resourceTagLine = content.performerName;
            _resourceDescription = title.comment;
            resource = title;
          }
      }
      if (bItem != null) {
        _resourceName = bItem.name;
        _resourceTagLine = bItem.tagLine;
        _resourceDescription = bItem.description;
        resource = bItem;
      }
    }
    return this;
  }

  @override
  Map<String, Object?> toJson() =>
      {
        'uid': uid,
        'status': status,
        'resource_type': resourceType,
        'resource_uid': resourceUid,
        'external_content_url': externalContentUrl,
        'item_klass': itemKlass,
        'tags': tags,
        'item_attributes': itemAttributes,
        'count': count,
        'subscription_status': subscriptionStatus,
        // future?
        //'review_status': reviewStatus,
        //'reviewed_on': reviewedOn?.toIso8601String(),
        //'created_at': createdAt?.toIso8601String(),
      };

  static List<ListenerItem> addListFromJson(List<dynamic>? rawList) {
    List<ListenerItem> items = [];
    if (rawList != null && rawList.isNotEmpty) {
      for (var rp in rawList) {
        items.add(ListenerItem.fromJson(rp));
      }
    }
    return (items);
  }


}
