/**
 * Clinical Trials Ingestion Service
 *
 * Orchestrates the continuous ingestion of breast cancer trials from ClinicalTrials.gov
 * Handles upserts, deduplication, and logging
 */

import { prisma } from '@/lib/prisma';

import { clinicalTrialsClient } from './client';
import { TrialTransformer } from './transformer';

import type { Study } from './types';

export interface IngestionResult {
  success: boolean;
  trialsProcessed: number;
  trialsNew: number;
  trialsUpdated: number;
  errors: string[];
}

export class TrialIngestionService {
  /**
   * Ingest all breast cancer trials
   * This is typically run on initial setup
   */
  async ingestAll(): Promise<IngestionResult> {
    console.log('Starting full ingestion of breast cancer trials...');

    const logId = await this.createIngestionLog();
    const result: IngestionResult = {
      success: true,
      trialsProcessed: 0,
      trialsNew: 0,
      trialsUpdated: 0,
      errors: [],
    };

    try {
      // Fetch all recruiting/active breast cancer trials
      const statuses = [
        'RECRUITING',
        'NOT_YET_RECRUITING',
        'ENROLLING_BY_INVITATION',
        'ACTIVE_NOT_RECRUITING',
      ];

      for (const status of statuses) {
        console.log(`Fetching trials with status: ${status}`);

        const generator = clinicalTrialsClient.fetchAllTrials({
          'query.cond': 'breast cancer',
          'filter.overallStatus': status,
          pageSize: 100,
        });

        for await (const response of generator) {
          const batchResult = await this.processTrialBatch(response.studies);
          result.trialsProcessed += batchResult.processed;
          result.trialsNew += batchResult.new;
          result.trialsUpdated += batchResult.updated;
          result.errors.push(...batchResult.errors);

          console.log(
            `Processed batch: ${batchResult.processed} trials ` +
              `(${batchResult.new} new, ${batchResult.updated} updated)`
          );
        }
      }

      console.log(`Ingestion complete. Total: ${result.trialsProcessed} trials`);

      await this.completeIngestionLog(logId, 'SUCCESS', result);
      return result;
    } catch (error) {
      console.error('Ingestion failed:', error);
      result.success = false;
      result.errors.push(error instanceof Error ? error.message : String(error));

      await this.completeIngestionLog(logId, 'FAILURE', result);
      return result;
    }
  }

  /**
   * Ingest only trials updated since last ingestion
   * This is run by the cron job for incremental updates
   */
  async ingestRecent(hoursBack: number = 24): Promise<IngestionResult> {
    console.log(`Ingesting trials updated in last ${hoursBack} hours...`);

    const logId = await this.createIngestionLog();
    const result: IngestionResult = {
      success: true,
      trialsProcessed: 0,
      trialsNew: 0,
      trialsUpdated: 0,
      errors: [],
    };

    try {
      const since = new Date(Date.now() - hoursBack * 60 * 60 * 1000);

      // Fetch all breast cancer trials (we'll filter by date after fetching)
      // Note: ClinicalTrials.gov API doesn't have a built-in "updated since" filter
      const response = await clinicalTrialsClient.fetchBreastCancerTrialsSince(since);

      // Filter trials updated since the cutoff date
      const recentTrials = response.studies.filter(study =>
        TrialTransformer.isUpdatedSince(study, since)
      );

      console.log(`Found ${recentTrials.length} trials updated since ${since.toISOString()}`);

      if (recentTrials.length > 0) {
        const batchResult = await this.processTrialBatch(recentTrials);
        result.trialsProcessed = batchResult.processed;
        result.trialsNew = batchResult.new;
        result.trialsUpdated = batchResult.updated;
        result.errors = batchResult.errors;
      }

      await this.completeIngestionLog(logId, 'SUCCESS', result);
      return result;
    } catch (error) {
      console.error('Recent ingestion failed:', error);
      result.success = false;
      result.errors.push(error instanceof Error ? error.message : String(error));

      await this.completeIngestionLog(logId, 'FAILURE', result);
      return result;
    }
  }

  /**
   * Process a batch of trials (upsert to database)
   */
  private async processTrialBatch(studies: Study[]): Promise<{
    processed: number;
    new: number;
    updated: number;
    errors: string[];
  }> {
    const result = {
      processed: 0,
      new: 0,
      updated: 0,
      errors: [] as string[],
    };

    for (const study of studies) {
      try {
        // Only process breast cancer related trials
        if (!TrialTransformer.isBreastCancerRelated(study)) {
          continue;
        }

        const transformed = TrialTransformer.transform(study);
        const relevanceScore = TrialTransformer.calculateRelevanceScore(study);

        // Check if trial already exists
        const existing = await prisma.clinicalTrial.findUnique({
          where: { nctId: transformed.nctId },
        });

        // Upsert trial
        await prisma.clinicalTrial.upsert({
          where: { nctId: transformed.nctId },
          create: {
            ...transformed,
            relevanceScore,
          },
          update: {
            ...transformed,
            relevanceScore,
          },
        });

        result.processed++;
        if (existing) {
          result.updated++;
        } else {
          result.new++;
        }
      } catch (error) {
        const nctId = study.protocolSection.identificationModule.nctId;
        const errorMsg = `Failed to process trial ${nctId}: ${error instanceof Error ? error.message : String(error)}`;
        console.error(errorMsg);
        result.errors.push(errorMsg);
      }
    }

    return result;
  }

  /**
   * Create an ingestion log entry
   */
  private async createIngestionLog(): Promise<string> {
    const log = await prisma.ingestionLog.create({
      data: {
        status: 'IN_PROGRESS',
        trialsProcessed: 0,
        trialsNew: 0,
        trialsUpdated: 0,
      },
    });

    return log.id;
  }

  /**
   * Complete an ingestion log entry
   */
  private async completeIngestionLog(
    logId: string,
    status: 'SUCCESS' | 'FAILURE' | 'PARTIAL',
    result: IngestionResult
  ): Promise<void> {
    await prisma.ingestionLog.update({
      where: { id: logId },
      data: {
        status,
        trialsProcessed: result.trialsProcessed,
        trialsNew: result.trialsNew,
        trialsUpdated: result.trialsUpdated,
        errorMessage: result.errors.length > 0 ? result.errors.join('\n') : null,
        completedAt: new Date(),
      },
    });
  }

  /**
   * Get ingestion statistics
   */
  async getStats() {
    const [totalTrials, recentLogs, trialsByStatus] = await Promise.all([
      prisma.clinicalTrial.count(),
      prisma.ingestionLog.findMany({
        take: 10,
        orderBy: { startedAt: 'desc' },
      }),
      prisma.clinicalTrial.groupBy({
        by: ['overallStatus'],
        _count: true,
      }),
    ]);

    return {
      totalTrials,
      recentLogs,
      trialsByStatus,
    };
  }
}

// Singleton instance
export const trialIngestionService = new TrialIngestionService();
