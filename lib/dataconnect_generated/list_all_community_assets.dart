part of 'generated.dart';

class ListAllCommunityAssetsVariablesBuilder {
  
  final FirebaseDataConnect _dataConnect;
  ListAllCommunityAssetsVariablesBuilder(this._dataConnect, );
  Deserializer<ListAllCommunityAssetsData> dataDeserializer = (dynamic json)  => ListAllCommunityAssetsData.fromJson(jsonDecode(json));
  
  Future<QueryResult<ListAllCommunityAssetsData, void>> execute() {
    return ref().execute();
  }

  QueryRef<ListAllCommunityAssetsData, void> ref() {
    
    return _dataConnect.query("ListAllCommunityAssets", dataDeserializer, emptySerializer, null);
  }
}

@immutable
class ListAllCommunityAssetsCommunityAssets {
  final String id;
  final String name;
  final String type;
  final String? description;
  final String? imageUrl;
  final String? locationCoordinates;
  final Timestamp createdAt;
  ListAllCommunityAssetsCommunityAssets.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  type = nativeFromJson<String>(json['type']),
  description = json['description'] == null ? null : nativeFromJson<String>(json['description']),
  imageUrl = json['imageUrl'] == null ? null : nativeFromJson<String>(json['imageUrl']),
  locationCoordinates = json['locationCoordinates'] == null ? null : nativeFromJson<String>(json['locationCoordinates']),
  createdAt = Timestamp.fromJson(json['createdAt']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListAllCommunityAssetsCommunityAssets otherTyped = other as ListAllCommunityAssetsCommunityAssets;
    return id == otherTyped.id && 
    name == otherTyped.name && 
    type == otherTyped.type && 
    description == otherTyped.description && 
    imageUrl == otherTyped.imageUrl && 
    locationCoordinates == otherTyped.locationCoordinates && 
    createdAt == otherTyped.createdAt;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, name.hashCode, type.hashCode, description.hashCode, imageUrl.hashCode, locationCoordinates.hashCode, createdAt.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    json['type'] = nativeToJson<String>(type);
    if (description != null) {
      json['description'] = nativeToJson<String?>(description);
    }
    if (imageUrl != null) {
      json['imageUrl'] = nativeToJson<String?>(imageUrl);
    }
    if (locationCoordinates != null) {
      json['locationCoordinates'] = nativeToJson<String?>(locationCoordinates);
    }
    json['createdAt'] = createdAt.toJson();
    return json;
  }

  const ListAllCommunityAssetsCommunityAssets({
    required this.id,
    required this.name,
    required this.type,
    this.description,
    this.imageUrl,
    this.locationCoordinates,
    required this.createdAt,
  });
}

@immutable
class ListAllCommunityAssetsData {
  final List<ListAllCommunityAssetsCommunityAssets> communityAssets;
  ListAllCommunityAssetsData.fromJson(dynamic json):
  
  communityAssets = (json['communityAssets'] as List<dynamic>)
        .map((e) => ListAllCommunityAssetsCommunityAssets.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListAllCommunityAssetsData otherTyped = other as ListAllCommunityAssetsData;
    return communityAssets == otherTyped.communityAssets;
    
  }
  @override
  int get hashCode => communityAssets.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['communityAssets'] = communityAssets.map((e) => e.toJson()).toList();
    return json;
  }

  const ListAllCommunityAssetsData({
    required this.communityAssets,
  });
}

