#!/usr/bin/env tsx
/**
 * Manual script to trigger clinical trial ingestion
 *
 * Usage:
 *   npm run ingest-trials          # Ingest recent updates (24h)
 *   npm run ingest-trials -- --full  # Full ingestion
 *   npm run ingest-trials -- --hours=48  # Last 48 hours
 */

import { trialIngestionService } from '../src/lib/clinicalTrials/ingestion';

async function main() {
  const args = process.argv.slice(2);
  const fullIngestion = args.includes('--full');

  const hoursArg = args.find(arg => arg.startsWith('--hours='));
  const hoursBack = hoursArg ? parseInt(hoursArg.split('=')[1]) : 24;

  console.log('='.repeat(60));
  console.log('Clinical Trial Ingestion');
  console.log('='.repeat(60));
  console.log(`Mode: ${fullIngestion ? 'FULL' : 'INCREMENTAL'}`);
  if (!fullIngestion) {
    console.log(`Looking back: ${hoursBack} hours`);
  }
  console.log('='.repeat(60));
  console.log('');

  try {
    const result = fullIngestion
      ? await trialIngestionService.ingestAll()
      : await trialIngestionService.ingestRecent(hoursBack);

    console.log('');
    console.log('='.repeat(60));
    console.log('RESULTS');
    console.log('='.repeat(60));
    console.log(`Status: ${result.success ? 'SUCCESS' : 'FAILURE'}`);
    console.log(`Trials Processed: ${result.trialsProcessed}`);
    console.log(`New Trials: ${result.trialsNew}`);
    console.log(`Updated Trials: ${result.trialsUpdated}`);
    console.log(`Errors: ${result.errors.length}`);

    if (result.errors.length > 0) {
      console.log('');
      console.log('Errors:');
      result.errors.slice(0, 10).forEach(err => {
        console.log(`  - ${err}`);
      });
      if (result.errors.length > 10) {
        console.log(`  ... and ${result.errors.length - 10} more errors`);
      }
    }

    console.log('='.repeat(60));

    // Get statistics
    const stats = await trialIngestionService.getStats();
    console.log('');
    console.log('DATABASE STATISTICS');
    console.log('='.repeat(60));
    console.log(`Total Trials in Database: ${stats.totalTrials}`);
    console.log('');
    console.log('Trials by Status:');
    stats.trialsByStatus.forEach(({ overallStatus, _count }) => {
      console.log(`  ${overallStatus}: ${_count}`);
    });
    console.log('='.repeat(60));

    process.exit(result.success ? 0 : 1);
  } catch (error) {
    console.error('');
    console.error('FATAL ERROR:');
    console.error(error);
    process.exit(1);
  }
}

void main();
