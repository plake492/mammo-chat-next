/**
 * TypeScript types for ClinicalTrials.gov API v2 responses
 * Based on the OpenAPI 3.0 specification
 */

export interface ClinicalTrialsResponse {
  studies: Study[];
  nextPageToken?: string;
  totalCount?: number;
}

export interface Study {
  protocolSection: ProtocolSection;
  derivedSection?: DerivedSection;
}

export interface ProtocolSection {
  identificationModule: IdentificationModule;
  statusModule: StatusModule;
  descriptionModule?: DescriptionModule;
  conditionsModule?: ConditionsModule;
  designModule?: DesignModule;
  armsInterventionsModule?: ArmsInterventionsModule;
  outcomesModule?: OutcomesModule;
  eligibilityModule?: EligibilityModule;
  contactsLocationsModule?: ContactsLocationsModule;
  sponsorCollaboratorsModule?: SponsorCollaboratorsModule;
  oversightModule?: OversightModule;
  ipdSharingStatementModule?: IpdSharingStatementModule;
}

export interface IdentificationModule {
  nctId: string;
  orgStudyIdInfo?: {
    id: string;
  };
  organization?: {
    fullName: string;
    class: string;
  };
  briefTitle: string;
  officialTitle?: string;
}

export interface StatusModule {
  statusVerifiedDate?: string;
  overallStatus: string;
  expandedAccessInfo?: {
    hasExpandedAccess: boolean;
  };
  startDateStruct?: DateStruct;
  primaryCompletionDateStruct?: DateStruct;
  completionDateStruct?: DateStruct;
  studyFirstSubmitDate?: string;
  studyFirstSubmitQcDate?: string;
  studyFirstPostDateStruct?: DateStruct;
  lastUpdateSubmitDate?: string;
  lastUpdatePostDateStruct?: DateStruct;
}

export interface DateStruct {
  date: string;
  type?: string;
}

export interface DescriptionModule {
  briefSummary?: string;
  detailedDescription?: string;
}

export interface ConditionsModule {
  conditions?: string[];
  keywords?: string[];
}

export interface DesignModule {
  studyType: string;
  phases?: string[];
  designInfo?: {
    allocation?: string;
    interventionModel?: string;
    interventionModelDescription?: string;
    primaryPurpose?: string;
    maskingInfo?: {
      masking?: string;
    };
  };
  enrollmentInfo?: {
    count: number;
    type?: string;
  };
}

export interface ArmsInterventionsModule {
  armGroups?: ArmGroup[];
  interventions?: Intervention[];
}

export interface ArmGroup {
  label: string;
  type?: string;
  description?: string;
  interventionNames?: string[];
}

export interface Intervention {
  type: string;
  name: string;
  description?: string;
  armGroupLabels?: string[];
  otherNames?: string[];
}

export interface OutcomesModule {
  primaryOutcomes?: Outcome[];
  secondaryOutcomes?: Outcome[];
}

export interface Outcome {
  measure: string;
  description?: string;
  timeFrame?: string;
}

export interface EligibilityModule {
  eligibilityCriteria?: string;
  healthyVolunteers?: boolean;
  sex?: string;
  minimumAge?: string;
  maximumAge?: string;
  stdAges?: string[];
}

export interface ContactsLocationsModule {
  centralContacts?: Contact[];
  overallOfficials?: Official[];
  locations?: Location[];
}

export interface Contact {
  name: string;
  role?: string;
  phone?: string;
  email?: string;
}

export interface Official {
  name: string;
  affiliation?: string;
  role?: string;
}

export interface Location {
  facility?: string;
  status?: string;
  city?: string;
  state?: string;
  zip?: string;
  country?: string;
  contacts?: Contact[];
  geoPoint?: {
    lat: number;
    lon: number;
  };
}

export interface SponsorCollaboratorsModule {
  responsibleParty?: {
    type?: string;
    investigatorFullName?: string;
    investigatorTitle?: string;
    investigatorAffiliation?: string;
  };
  leadSponsor?: {
    name: string;
    class?: string;
  };
  collaborators?: Array<{
    name: string;
    class?: string;
  }>;
}

export interface OversightModule {
  oversightHasDmc?: boolean;
  isFdaRegulatedDrug?: boolean;
  isFdaRegulatedDevice?: boolean;
  isUsExport?: boolean;
}

export interface IpdSharingStatementModule {
  ipdSharing?: string;
  description?: string;
  infoTypes?: string[];
  timeFrame?: string;
  accessCriteria?: string;
}

export interface DerivedSection {
  miscInfoModule?: {
    versionHolder?: string;
  };
  conditionBrowseModule?: {
    meshes?: Array<{
      id: string;
      term: string;
    }>;
  };
}

/**
 * Query parameters for ClinicalTrials.gov API
 */
export interface TrialsQueryParams {
  'query.cond'?: string;
  'query.term'?: string;
  'query.intr'?: string;
  'query.titles'?: string;
  'query.outc'?: string;
  'query.spons'?: string;
  'query.lead'?: string;
  'query.id'?: string;
  'query.patient'?: string;
  'filter.overallStatus'?: string | string[];
  'filter.geo'?: string;
  'filter.ids'?: string;
  'filter.advanced'?: string;
  countTotal?: boolean;
  pageSize?: number;
  pageToken?: string;
  sort?: string;
  fields?: string;
}
