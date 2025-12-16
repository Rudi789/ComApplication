# dataconnect_generated SDK

## Installation
```sh
flutter pub get firebase_data_connect
flutterfire configure
```
For more information, see [Flutter for Firebase installation documentation](https://firebase.google.com/docs/data-connect/flutter-sdk#use-core).

## Data Connect instance
Each connector creates a static class, with an instance of the `DataConnect` class that can be used to connect to your Data Connect backend and call operations.

### Connecting to the emulator

```dart
String host = 'localhost'; // or your host name
int port = 9399; // or your port number
ExampleConnector.instance.dataConnect.useDataConnectEmulator(host, port);
```

You can also call queries and mutations by using the connector class.
## Queries

### ListAllCommunityAssets
#### Required Arguments
```dart
// No required arguments
ExampleConnector.instance.listAllCommunityAssets().execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListAllCommunityAssetsData, void>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.listAllCommunityAssets();
ListAllCommunityAssetsData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
final ref = ExampleConnector.instance.listAllCommunityAssets().ref();
ref.execute();

ref.subscribe(...);
```


### ListProjectsByName
#### Required Arguments
```dart
String name = ...;
ExampleConnector.instance.listProjectsByName(
  name: name,
).execute();
```



#### Return Type
`execute()` returns a `QueryResult<ListProjectsByNameData, ListProjectsByNameVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

/// Result of a query request. Created to hold extra variables in the future.
class QueryResult<Data, Variables> extends OperationResult<Data, Variables> {
  QueryResult(super.dataConnect, super.data, super.ref);
}

final result = await ExampleConnector.instance.listProjectsByName(
  name: name,
);
ListProjectsByNameData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String name = ...;

final ref = ExampleConnector.instance.listProjectsByName(
  name: name,
).ref();
ref.execute();

ref.subscribe(...);
```

## Mutations

### AddNewProject
#### Required Arguments
```dart
String name = ...;
String projectType = ...;
DateTime startDate = ...;
double estimatedCost = ...;
String status = ...;
ExampleConnector.instance.addNewProject(
  name: name,
  projectType: projectType,
  startDate: startDate,
  estimatedCost: estimatedCost,
  status: status,
).execute();
```

#### Optional Arguments
We return a builder for each query. For AddNewProject, we created `AddNewProjectBuilder`. For queries and mutations with optional parameters, we return a builder class.
The builder pattern allows Data Connect to distinguish between fields that haven't been set and fields that have been set to null. A field can be set by calling its respective setter method like below:
```dart
class AddNewProjectVariablesBuilder {
  ...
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

  ...
}
ExampleConnector.instance.addNewProject(
  name: name,
  projectType: projectType,
  startDate: startDate,
  estimatedCost: estimatedCost,
  status: status,
)
.description(description)
.endDate(endDate)
.actualCost(actualCost)
.execute();
```

#### Return Type
`execute()` returns a `OperationResult<AddNewProjectData, AddNewProjectVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.addNewProject(
  name: name,
  projectType: projectType,
  startDate: startDate,
  estimatedCost: estimatedCost,
  status: status,
);
AddNewProjectData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String name = ...;
String projectType = ...;
DateTime startDate = ...;
double estimatedCost = ...;
String status = ...;

final ref = ExampleConnector.instance.addNewProject(
  name: name,
  projectType: projectType,
  startDate: startDate,
  estimatedCost: estimatedCost,
  status: status,
).ref();
ref.execute();
```


### UpdateProjectStatus
#### Required Arguments
```dart
String id = ...;
String status = ...;
ExampleConnector.instance.updateProjectStatus(
  id: id,
  status: status,
).execute();
```



#### Return Type
`execute()` returns a `OperationResult<UpdateProjectStatusData, UpdateProjectStatusVariables>`
```dart
/// Result of an Operation Request (query/mutation).
class OperationResult<Data, Variables> {
  OperationResult(this.dataConnect, this.data, this.ref);
  Data data;
  OperationRef<Data, Variables> ref;
  FirebaseDataConnect dataConnect;
}

final result = await ExampleConnector.instance.updateProjectStatus(
  id: id,
  status: status,
);
UpdateProjectStatusData data = result.data;
final ref = result.ref;
```

#### Getting the Ref
Each builder returns an `execute` function, which is a helper function that creates a `Ref` object, and executes the underlying operation.
An example of how to use the `Ref` object is shown below:
```dart
String id = ...;
String status = ...;

final ref = ExampleConnector.instance.updateProjectStatus(
  id: id,
  status: status,
).ref();
ref.execute();
```

