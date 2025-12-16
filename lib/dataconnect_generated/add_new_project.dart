part of 'generated.dart';

class AddNewProjectVariablesBuilder {
  String name;
  String projectType;
  DateTime startDate;
  double estimatedCost;
  String status;
  final Optional<String> _description = Optional.optional(
    nativeFromJson,
    nativeToJson,
  );
  final Optional<DateTime> _endDate = Optional.optional(
    nativeFromJson,
    nativeToJson,
  );
  final Optional<double> _actualCost = Optional.optional(
    nativeFromJson,
    nativeToJson,
  );

  final FirebaseDataConnect _dataConnect;
  AddNewProjectVariablesBuilder description(String? t) {
    _description.value = t;
    return this;
  }

  AddNewProjectVariablesBuilder endDate(DateTime? t) {
    _endDate.value = t;
    return this;
  }

  AddNewProjectVariablesBuilder actualCost(double? t) {
    _actualCost.value = t;
    return this;
  }

  AddNewProjectVariablesBuilder(
    this._dataConnect, {
    required this.name,
    required this.projectType,
    required this.startDate,
    required this.estimatedCost,
    required this.status,
  });
  Deserializer<AddNewProjectData> dataDeserializer = (dynamic json) =>
      AddNewProjectData.fromJson(jsonDecode(json));
  Serializer<AddNewProjectVariables> varsSerializer =
      (AddNewProjectVariables vars) => jsonEncode(vars.toJson());
  Future<OperationResult<AddNewProjectData, AddNewProjectVariables>> execute() {
    return ref().execute();
  }

  MutationRef<AddNewProjectData, AddNewProjectVariables> ref() {
    AddNewProjectVariables vars = AddNewProjectVariables(
      name: name,
      projectType: projectType,
      startDate: startDate,
      estimatedCost: estimatedCost,
      status: status,
      description: _description,
      endDate: _endDate,
      actualCost: _actualCost,
    );
    return _dataConnect.mutation(
      "AddNewProject",
      dataDeserializer,
      varsSerializer,
      vars,
    );
  }
}

@immutable
class AddNewProjectProjectInsert {
  final String id;
  AddNewProjectProjectInsert.fromJson(dynamic json)
    : id = nativeFromJson<String>(json['id']);
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }

    final AddNewProjectProjectInsert otherTyped =
        other as AddNewProjectProjectInsert;
    return id == otherTyped.id;
  }

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['id'] = nativeToJson<String>(id);
    return json;
  }

  const AddNewProjectProjectInsert({required this.id});
}

@immutable
class AddNewProjectData {
  final AddNewProjectProjectInsert projectInsert;
  AddNewProjectData.fromJson(dynamic json)
    : projectInsert = AddNewProjectProjectInsert.fromJson(
        json['project_insert'],
      );
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }

    final AddNewProjectData otherTyped = other as AddNewProjectData;
    return projectInsert == otherTyped.projectInsert;
  }

  @override
  int get hashCode => projectInsert.hashCode;

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['project_insert'] = projectInsert.toJson();
    return json;
  }

  const AddNewProjectData({required this.projectInsert});
}

@immutable
class AddNewProjectVariables {
  final String name;
  final String projectType;
  final DateTime startDate;
  final double estimatedCost;
  final String status;
  final Optional<String> description;
  final Optional<DateTime> endDate;
  final Optional<double> actualCost;
  @Deprecated(
    'fromJson is deprecated for Variable classes as they are no longer required for deserialization.',
  )
  AddNewProjectVariables.fromJson(Map<String, dynamic> json)
    : name = nativeFromJson<String>(json['name']),
      projectType = nativeFromJson<String>(json['projectType']),
      startDate = nativeFromJson<DateTime>(json['startDate']),
      estimatedCost = nativeFromJson<double>(json['estimatedCost']),
      status = nativeFromJson<String>(json['status']),
      description = Optional.optional(nativeFromJson, nativeToJson),
      endDate = Optional.optional(nativeFromJson, nativeToJson),
      actualCost = Optional.optional(nativeFromJson, nativeToJson) {
    description.value = json['description'] == null
        ? null
        : nativeFromJson<String>(json['description']);

    endDate.value = json['endDate'] == null
        ? null
        : nativeFromJson<DateTime>(json['endDate']);

    actualCost.value = json['actualCost'] == null
        ? null
        : nativeFromJson<double>(json['actualCost']);
  }
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    if (other.runtimeType != runtimeType) {
      return false;
    }

    final AddNewProjectVariables otherTyped = other as AddNewProjectVariables;
    return name == otherTyped.name &&
        projectType == otherTyped.projectType &&
        startDate == otherTyped.startDate &&
        estimatedCost == otherTyped.estimatedCost &&
        status == otherTyped.status &&
        description == otherTyped.description &&
        endDate == otherTyped.endDate &&
        actualCost == otherTyped.actualCost;
  }

  @override
  int get hashCode => Object.hashAll([
    name.hashCode,
    projectType.hashCode,
    startDate.hashCode,
    estimatedCost.hashCode,
    status.hashCode,
    description.hashCode,
    endDate.hashCode,
    actualCost.hashCode,
  ]);

  Map<String, dynamic> toJson() {
    Map<String, dynamic> json = {};
    json['name'] = nativeToJson<String>(name);
    json['projectType'] = nativeToJson<String>(projectType);
    json['startDate'] = nativeToJson<DateTime>(startDate);
    json['estimatedCost'] = nativeToJson<double>(estimatedCost);
    json['status'] = nativeToJson<String>(status);
    if (description.state == OptionalState.set) {
      json['description'] = description.toJson();
    }
    if (endDate.state == OptionalState.set) {
      json['endDate'] = endDate.toJson();
    }
    if (actualCost.state == OptionalState.set) {
      json['actualCost'] = actualCost.toJson();
    }
    return json;
  }

  const AddNewProjectVariables({
    required this.name,
    required this.projectType,
    required this.startDate,
    required this.estimatedCost,
    required this.status,
    required this.description,
    required this.endDate,
    required this.actualCost,
  });
}
