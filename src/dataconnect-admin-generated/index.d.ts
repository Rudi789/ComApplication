import { ConnectorConfig, DataConnect, OperationOptions, ExecuteOperationResponse } from 'firebase-admin/data-connect';

export const connectorConfig: ConnectorConfig;

export type TimestampString = string;
export type UUIDString = string;
export type Int64String = string;
export type DateString = string;


export interface AddNewProjectData {
  project_insert: {
    id: UUIDString;
  };
}

export interface AddNewProjectVariables {
  name: string;
  projectType: string;
  startDate: DateString;
  estimatedCost: number;
  status: string;
  description?: string | null;
  endDate?: DateString | null;
  actualCost?: number | null;
}

export interface CommunityAsset_Key {
  id: UUIDString;
  __typename?: 'CommunityAsset_Key';
}

export interface ListAllCommunityAssetsData {
  communityAssets: ({
    id: UUIDString;
    name: string;
    type: string;
    description?: string | null;
    imageUrl?: string | null;
    locationCoordinates?: string | null;
    createdAt: TimestampString;
  } & CommunityAsset_Key)[];
}

export interface ListProjectsByNameData {
  projects: ({
    id: UUIDString;
    name: string;
    projectType: string;
    startDate: DateString;
    estimatedCost: number;
    status: string;
    description?: string | null;
    endDate?: DateString | null;
    actualCost?: number | null;
  } & Project_Key)[];
}

export interface ListProjectsByNameVariables {
  name: string;
}

export interface ProjectAsset_Key {
  projectId: UUIDString;
  communityAssetId: UUIDString;
  __typename?: 'ProjectAsset_Key';
}

export interface ProjectUpdate_Key {
  id: UUIDString;
  __typename?: 'ProjectUpdate_Key';
}

export interface Project_Key {
  id: UUIDString;
  __typename?: 'Project_Key';
}

export interface UpdateProjectStatusData {
  project_update?: {
    id: UUIDString;
  };
}

export interface UpdateProjectStatusVariables {
  id: UUIDString;
  status: string;
}

export interface User_Key {
  id: UUIDString;
  __typename?: 'User_Key';
}

/** Generated Node Admin SDK operation action function for the 'AddNewProject' Mutation. Allow users to execute without passing in DataConnect. */
export function addNewProject(dc: DataConnect, vars: AddNewProjectVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<AddNewProjectData>>;
/** Generated Node Admin SDK operation action function for the 'AddNewProject' Mutation. Allow users to pass in custom DataConnect instances. */
export function addNewProject(vars: AddNewProjectVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<AddNewProjectData>>;

/** Generated Node Admin SDK operation action function for the 'ListAllCommunityAssets' Query. Allow users to execute without passing in DataConnect. */
export function listAllCommunityAssets(dc: DataConnect, options?: OperationOptions): Promise<ExecuteOperationResponse<ListAllCommunityAssetsData>>;
/** Generated Node Admin SDK operation action function for the 'ListAllCommunityAssets' Query. Allow users to pass in custom DataConnect instances. */
export function listAllCommunityAssets(options?: OperationOptions): Promise<ExecuteOperationResponse<ListAllCommunityAssetsData>>;

/** Generated Node Admin SDK operation action function for the 'UpdateProjectStatus' Mutation. Allow users to execute without passing in DataConnect. */
export function updateProjectStatus(dc: DataConnect, vars: UpdateProjectStatusVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateProjectStatusData>>;
/** Generated Node Admin SDK operation action function for the 'UpdateProjectStatus' Mutation. Allow users to pass in custom DataConnect instances. */
export function updateProjectStatus(vars: UpdateProjectStatusVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<UpdateProjectStatusData>>;

/** Generated Node Admin SDK operation action function for the 'ListProjectsByName' Query. Allow users to execute without passing in DataConnect. */
export function listProjectsByName(dc: DataConnect, vars: ListProjectsByNameVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListProjectsByNameData>>;
/** Generated Node Admin SDK operation action function for the 'ListProjectsByName' Query. Allow users to pass in custom DataConnect instances. */
export function listProjectsByName(vars: ListProjectsByNameVariables, options?: OperationOptions): Promise<ExecuteOperationResponse<ListProjectsByNameData>>;

