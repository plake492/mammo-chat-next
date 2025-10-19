/**
 * Transforms ClinicalTrials.gov API responses into database format
 */

import type { Study } from './types';
import type { Prisma } from '@prisma/client';

export interface TransformedTrial {
  nctId: string;
  briefTitle: string;
  officialTitle: string | null;
  overallStatus: string;
  phase: string[];
  studyType: string;
  briefSummary: string | null;
  detailedDescription: string | null;
  conditions: string[];
  keywords: string[];
  enrollmentCount: number | null;
  enrollmentType: string | null;
  startDate: Date | null;
  completionDate: Date | null;
  primaryCompletionDate: Date | null;
  lastUpdatePosted: Date | null;
  studyFirstPosted: Date | null;
  eligibilityCriteria: string | null;
  sex: string | null;
  minimumAge: string | null;
  maximumAge: string | null;
  healthyVolunteers: boolean;
  locations: Prisma.JsonValue | null;
  armGroups: Prisma.JsonValue | null;
  interventions: Prisma.JsonValue | null;
  primaryOutcomes: Prisma.JsonValue | null;
  secondaryOutcomes: Prisma.JsonValue | null;
  organization: string | null;
  leadSponsor: string | null;
  responsibleParty: Prisma.JsonValue | null;
  rawData: Prisma.JsonValue;
}

export class TrialTransformer {
  /**
   * Transform a Study from API format to database format
   */
  static transform(study: Study): TransformedTrial {
    const { protocolSection } = study;

    return {
      nctId: protocolSection.identificationModule.nctId,
      briefTitle: protocolSection.identificationModule.briefTitle,
      officialTitle: protocolSection.identificationModule.officialTitle ?? null,
      overallStatus: protocolSection.statusModule.overallStatus,
      phase: protocolSection.designModule?.phases ?? [],
      studyType: protocolSection.designModule?.studyType ?? 'UNKNOWN',

      // Descriptions
      briefSummary: protocolSection.descriptionModule?.briefSummary ?? null,
      detailedDescription: protocolSection.descriptionModule?.detailedDescription ?? null,

      // Conditions and Keywords
      conditions: protocolSection.conditionsModule?.conditions ?? [],
      keywords: protocolSection.conditionsModule?.keywords ?? [],

      // Enrollment
      enrollmentCount: protocolSection.designModule?.enrollmentInfo?.count ?? null,
      enrollmentType: protocolSection.designModule?.enrollmentInfo?.type ?? null,

      // Dates
      startDate: this.parseDate(protocolSection.statusModule.startDateStruct?.date),
      completionDate: this.parseDate(protocolSection.statusModule.completionDateStruct?.date),
      primaryCompletionDate: this.parseDate(
        protocolSection.statusModule.primaryCompletionDateStruct?.date
      ),
      lastUpdatePosted: this.parseDate(protocolSection.statusModule.lastUpdatePostDateStruct?.date),
      studyFirstPosted: this.parseDate(protocolSection.statusModule.studyFirstPostDateStruct?.date),

      // Eligibility
      eligibilityCriteria: protocolSection.eligibilityModule?.eligibilityCriteria ?? null,
      sex: protocolSection.eligibilityModule?.sex ?? null,
      minimumAge: protocolSection.eligibilityModule?.minimumAge ?? null,
      maximumAge: protocolSection.eligibilityModule?.maximumAge ?? null,
      healthyVolunteers: protocolSection.eligibilityModule?.healthyVolunteers ?? false,

      // Complex JSON fields
      locations: protocolSection.contactsLocationsModule?.locations ?? null,
      armGroups: protocolSection.armsInterventionsModule?.armGroups ?? null,
      interventions: protocolSection.armsInterventionsModule?.interventions ?? null,
      primaryOutcomes: protocolSection.outcomesModule?.primaryOutcomes ?? null,
      secondaryOutcomes: protocolSection.outcomesModule?.secondaryOutcomes ?? null,

      // Organization
      organization: protocolSection.identificationModule.organization?.fullName ?? null,
      leadSponsor: protocolSection.sponsorCollaboratorsModule?.leadSponsor?.name ?? null,
      responsibleParty: protocolSection.sponsorCollaboratorsModule?.responsibleParty ?? null,

      // Store complete raw data for future reference
      rawData: study as unknown as Prisma.JsonValue,
    };
  }

  /**
   * Transform multiple studies
   */
  static transformMany(studies: Study[]): TransformedTrial[] {
    return studies.map(study => this.transform(study));
  }

  /**
   * Parse date string to Date object
   * Handles various date formats from API (YYYY-MM-DD, YYYY-MM, YYYY)
   */
  private static parseDate(dateStr: string | undefined): Date | null {
    if (!dateStr) return null;

    try {
      // Handle partial dates (YYYY-MM or YYYY)
      if (dateStr.match(/^\d{4}$/)) {
        // Year only: use January 1st
        return new Date(`${dateStr}-01-01`);
      } else if (dateStr.match(/^\d{4}-\d{2}$/)) {
        // Year-Month: use first day of month
        return new Date(`${dateStr}-01`);
      } else {
        // Full date
        return new Date(dateStr);
      }
    } catch (error) {
      console.error(`Failed to parse date: ${dateStr}`, error);
      return null;
    }
  }

  /**
   * Check if a trial was updated since a given date
   */
  static isUpdatedSince(study: Study, since: Date): boolean {
    const lastUpdate = this.parseDate(
      study.protocolSection.statusModule.lastUpdatePostDateStruct?.date
    );

    if (!lastUpdate) return false;
    return lastUpdate >= since;
  }

  /**
   * Check if trial is breast cancer related
   */
  static isBreastCancerRelated(study: Study): boolean {
    const conditions = study.protocolSection.conditionsModule?.conditions ?? [];
    const keywords = study.protocolSection.conditionsModule?.keywords ?? [];
    const briefTitle = study.protocolSection.identificationModule.briefTitle.toLowerCase();
    const briefSummary = (
      study.protocolSection.descriptionModule?.briefSummary ?? ''
    ).toLowerCase();

    const breastCancerTerms = [
      'breast cancer',
      'breast neoplasm',
      'mammary carcinoma',
      'breast carcinoma',
      'ductal carcinoma',
      'lobular carcinoma',
      'triple negative',
      'her2 positive',
      'er positive',
      'pr positive',
      'metastatic breast',
    ];

    const allText = [
      ...conditions.map(c => c.toLowerCase()),
      ...keywords.map(k => k.toLowerCase()),
      briefTitle,
      briefSummary,
    ].join(' ');

    return breastCancerTerms.some(term => allText.includes(term));
  }

  /**
   * Calculate relevance score for a trial (0-1)
   * Higher score = more relevant for breast cancer patients
   */
  static calculateRelevanceScore(study: Study): number {
    let score = 0;

    // Status bonus
    const status = study.protocolSection.statusModule.overallStatus;
    if (status === 'RECRUITING') score += 0.3;
    else if (status === 'NOT_YET_RECRUITING') score += 0.2;
    else if (status === 'ENROLLING_BY_INVITATION') score += 0.15;
    else if (status === 'ACTIVE_NOT_RECRUITING') score += 0.1;

    // Phase bonus (later phases are typically more accessible)
    const phases = study.protocolSection.designModule?.phases ?? [];
    if (phases.includes('PHASE4')) score += 0.2;
    else if (phases.includes('PHASE3')) score += 0.15;
    else if (phases.includes('PHASE2')) score += 0.1;
    else if (phases.includes('PHASE1')) score += 0.05;

    // Enrollment size bonus (larger trials are typically more accessible)
    const enrollment = study.protocolSection.designModule?.enrollmentInfo?.count;
    if (enrollment) {
      if (enrollment >= 500) score += 0.2;
      else if (enrollment >= 200) score += 0.15;
      else if (enrollment >= 100) score += 0.1;
      else if (enrollment >= 50) score += 0.05;
    }

    // Location availability bonus
    const locations = study.protocolSection.contactsLocationsModule?.locations ?? [];
    if (locations.length > 20) score += 0.15;
    else if (locations.length > 10) score += 0.1;
    else if (locations.length > 5) score += 0.05;

    // Recency bonus (recently updated trials)
    const lastUpdate = this.parseDate(
      study.protocolSection.statusModule.lastUpdatePostDateStruct?.date
    );
    if (lastUpdate) {
      const daysSinceUpdate = (Date.now() - lastUpdate.getTime()) / (1000 * 60 * 60 * 24);
      if (daysSinceUpdate < 30) score += 0.15;
      else if (daysSinceUpdate < 90) score += 0.1;
      else if (daysSinceUpdate < 180) score += 0.05;
    }

    return Math.min(score, 1.0);
  }
}
