part of 'generated.dart';

class ListProjectsByNameVariablesBuilder {
  String name;

  final FirebaseDataConnect _dataConnect;
  ListProjectsByNameVariablesBuilder(this._dataConnect, {required  this.name,});
  Deserializer<ListProjectsByNameData> dataDeserializer = (dynamic json)  => ListProjectsByNameData.fromJson(jsonDecode(json));
  Serializer<ListProjectsByNameVariables> varsSerializer = (ListProjectsByNameVariables vars) => jsonEncode(vars.toJson());
  Future<QueryResult<ListProjectsByNameData, ListProjectsByNameVariables>> execute() {
    return ref().execute();
  }

  QueryRef<ListProjectsByNameData, ListProjectsByNameVariables> ref() {
    ListProjectsByNameVariables vars= ListProjectsByNameVariables(name: name,);
    return _dataConnect.query("ListProjectsByName", dataDeserializer, varsSerializer, vars);
  }
}

@immutable
class ListProjectsByNameProjects {
  final String id;
  final String name;
  final String projectType;
  final DateTime startDate;
  final double estimatedCost;
  final String status;
  final String? description;
  final DateTime? endDate;
  final double? actualCost;
  ListProjectsByNameProjects.fromJson(dynamic json):
  
  id = nativeFromJson<String>(json['id']),
  name = nativeFromJson<String>(json['name']),
  projectType = nativeFromJson<String>(json['projectType']),
  startDate = nativeFromJson<DateTime>(json['startDate']),
  estimatedCost = nativeFromJson<double>(json['estimatedCost']),
  status = nativeFromJson<String>(json['status']),
  description = json['description'] == null ? null : nativeFromJson<String>(json['description']),
  endDate = json['endDate'] == null ? null : nativeFromJson<DateTime>(json['endDate']),
  actualCost = json['actualCost'] == null ? null : nativeFromJson<double>(json['actualCost']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListProjectsByNameProjects otherTyped = other as ListProjectsByNameProjects;
    return id == otherTyped.id && 
    name == otherTyped.name && 
    projectType == otherTyped.projectType && 
    startDate == otherTyped.startDate && 
    estimatedCost == otherTyped.estimatedCost && 
    status == otherTyped.status && 
    description == otherTyped.description && 
    endDate == otherTyped.endDate && 
    actualCost == otherTyped.actualCost;
    
  }
  @override
  int get hashCode => Object.hashAll([id.hashCode, name.hashCode, projectType.hashCode, startDate.hashCode, estimatedCost.hashCode, status.hashCode, description.hashCode, endDate.hashCode, actualCost.hashCode]);
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    json['name'] = nativeToJson<String>(name);
    json['projectType'] = nativeToJson<String>(projectType);
    json['startDate'] = nativeToJson<DateTime>(startDate);
    json['estimatedCost'] = nativeToJson<double>(estimatedCost);
    json['status'] = nativeToJson<String>(status);
    if (description != null) {
      json['description'] = nativeToJson<String?>(description);
    }
    if (endDate != null) {
      json['endDate'] = nativeToJson<DateTime?>(endDate);
    }
    if (actualCost != null) {
      json['actualCost'] = nativeToJson<double?>(actualCost);
    }
    return json;
  }

  const ListProjectsByNameProjects({
    required this.id,
    required this.name,
    required this.projectType,
    required this.startDate,
    required this.estimatedCost,
    required this.status,
    this.description,
    this.endDate,
    this.actualCost,
  });
}

@immutable
class ListProjectsByNameData {
  final List<ListProjectsByNameProjects> projects;
  ListProjectsByNameData.fromJson(dynamic json):
  
  projects = (json['projects'] as List<dynamic>)
        .map((e) => ListProjectsByNameProjects.fromJson(e))
        .toList();
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListProjectsByNameData otherTyped = other as ListProjectsByNameData;
    return projects == otherTyped.projects;
    
  }
  @override
  int get hashCode => projects.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['projects'] = projects.map((e) => e.toJson()).toList();
    return json;
  }

  const ListProjectsByNameData({
    required this.projects,
  });
}

@immutable
class ListProjectsByNameVariables {
  final String name;
  @Deprecated('fromJson is deprecated for Variable classes as they are no longer required for deserialization.')
  ListProjectsByNameVariables.fromJson(Map<String, dynamic> json):
  
  name = nativeFromJson<String>(json['name']);
  @override
  bool operator ==(Object other) {
    if(identical(this, other)) {
      return true;
    }
    if(other.runtimeType != runtimeType) {
      return false;
    }

    final ListProjectsByNameVariables otherTyped = other as ListProjectsByNameVariables;
    return name == otherTyped.name;
    
  }
  @override
  int get hashCode => name.hashCode;
  

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['name'] = nativeToJson<String>(name);
    return json;
  }

  const ListProjectsByNameVariables({
    required this.name,
  });
}

