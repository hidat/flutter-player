import 'package:flutter_player/entities/player_entity.dart';

import '../../resources/api/resource.dart';

class ListenerItem(
  super.uid,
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
}) extends PlayerEntity {
  factory ListenerItem.fromJson(Map<String, Object?> json) {
    var uid = json['uid'] as String?;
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

    return this;
  }

  @override
  Map<String, Object?> toJson() => {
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
