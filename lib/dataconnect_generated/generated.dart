library;
import 'package:firebase_data_connect/firebase_data_connect.dart';
import 'package:flutter/foundation.dart';
import 'dart:convert';

part 'add_new_project.dart';

part 'list_all_community_assets.dart';

part 'update_project_status.dart';

part 'list_projects_by_name.dart';







class ExampleConnector {
  
  
  AddNewProjectVariablesBuilder addNewProject ({required String name, required String projectType, required DateTime startDate, required double estimatedCost, required String status, }) {
    return AddNewProjectVariablesBuilder(dataConnect, name: name,projectType: projectType,startDate: startDate,estimatedCost: estimatedCost,status: status,);
  }
  
  
  ListAllCommunityAssetsVariablesBuilder listAllCommunityAssets () {
    return ListAllCommunityAssetsVariablesBuilder(dataConnect, );
  }
  
  
  UpdateProjectStatusVariablesBuilder updateProjectStatus ({required String id, required String status, }) {
    return UpdateProjectStatusVariablesBuilder(dataConnect, id: id,status: status,);
  }
  
  
  ListProjectsByNameVariablesBuilder listProjectsByName ({required String name, }) {
    return ListProjectsByNameVariablesBuilder(dataConnect, name: name,);
  }
  

  static ConnectorConfig connectorConfig = ConnectorConfig(
    'us-east4',
    'example',
    'communityapp',
  );

  ExampleConnector({required this.dataConnect});
  static ExampleConnector get instance {
    return ExampleConnector(
        dataConnect: FirebaseDataConnect.instanceFor(
            connectorConfig: connectorConfig,
            sdkType: CallerSDKType.generated));
  }

  FirebaseDataConnect dataConnect;
}
