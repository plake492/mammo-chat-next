/**
 * Cron endpoint for continuous clinical trial ingestion
 *
 * POST /api/v1/cron/ingest-trials
 *
 * This endpoint should be called by a cron service (e.g., Vercel Cron, GitHub Actions)
 * to continuously ingest new and updated trials from ClinicalTrials.gov
 *
 * Security: Protected by CRON_SECRET environment variable
 */

import { NextRequest, NextResponse } from 'next/server';
import { trialIngestionService } from '@/lib/clinicalTrials/ingestion';

export const maxDuration = 300; // 5 minutes (Vercel timeout)
export const dynamic = 'force-dynamic';

export async function POST(request: NextRequest) {
  try {
    // Verify cron secret for security
    const authHeader = request.headers.get('authorization');
    const cronSecret = process.env.CRON_SECRET;

    if (!cronSecret) {
      console.error('CRON_SECRET not configured');
      return NextResponse.json(
        { error: 'Cron not configured' },
        { status: 500 }
      );
    }

    if (authHeader !== `Bearer ${cronSecret}`) {
      console.error('Invalid cron authorization');
      return NextResponse.json(
        { error: 'Unauthorized' },
        { status: 401 }
      );
    }

    // Parse optional parameters
    const body = await request.json().catch(() => ({}));
    const hoursBack = body.hoursBack || 24;
    const fullIngestion = body.fullIngestion || false;

    console.log(`Starting trial ingestion (full=${fullIngestion}, hoursBack=${hoursBack})`);

    // Run ingestion
    const result = fullIngestion
      ? await trialIngestionService.ingestAll()
      : await trialIngestionService.ingestRecent(hoursBack);

    // Return results
    return NextResponse.json({
      success: result.success,
      message: result.success
        ? 'Ingestion completed successfully'
        : 'Ingestion completed with errors',
      stats: {
        trialsProcessed: result.trialsProcessed,
        trialsNew: result.trialsNew,
        trialsUpdated: result.trialsUpdated,
        errorCount: result.errors.length
      },
      errors: result.errors.length > 0 ? result.errors.slice(0, 10) : undefined, // Limit error output
      timestamp: new Date().toISOString()
    });

  } catch (error) {
    console.error('Cron ingestion error:', error);
    return NextResponse.json(
      {
        success: false,
        error: error instanceof Error ? error.message : 'Unknown error',
        timestamp: new Date().toISOString()
      },
      { status: 500 }
    );
  }
}

// Also support GET for manual triggering with query params
export async function GET(request: NextRequest) {
  try {
    // Verify cron secret
    const authHeader = request.headers.get('authorization');
    const cronSecret = process.env.CRON_SECRET;

    if (!cronSecret) {
      return NextResponse.json(
        { error: 'Cron not configured' },
        { status: 500 }
      );
    }

    if (authHeader !== `Bearer ${cronSecret}`) {
      return NextResponse.json(
        { error: 'Unauthorized' },
        { status: 401 }
      );
    }

    // Get query params
    const searchParams = request.nextUrl.searchParams;
    const hoursBack = parseInt(searchParams.get('hoursBack') || '24');
    const fullIngestion = searchParams.get('full') === 'true';

    console.log(`Starting trial ingestion (full=${fullIngestion}, hoursBack=${hoursBack})`);

    // Run ingestion
    const result = fullIngestion
      ? await trialIngestionService.ingestAll()
      : await trialIngestionService.ingestRecent(hoursBack);

    // Return results
    return NextResponse.json({
      success: result.success,
      message: result.success
        ? 'Ingestion completed successfully'
        : 'Ingestion completed with errors',
      stats: {
        trialsProcessed: result.trialsProcessed,
        trialsNew: result.trialsNew,
        trialsUpdated: result.trialsUpdated,
        errorCount: result.errors.length
      },
      errors: result.errors.length > 0 ? result.errors.slice(0, 10) : undefined,
      timestamp: new Date().toISOString()
    });

  } catch (error) {
    console.error('Cron ingestion error:', error);
    return NextResponse.json(
      {
        success: false,
        error: error instanceof Error ? error.message : 'Unknown error',
        timestamp: new Date().toISOString()
      },
      { status: 500 }
    );
  }
}
