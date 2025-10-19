/**
 * Clinical Trials Statistics API
 *
 * GET /api/v1/trials/stats
 * Returns statistics about the trials database
 */

import { NextResponse } from 'next/server';

import { trialIngestionService } from '@/lib/clinicalTrials/ingestion';

export const dynamic = 'force-dynamic';

export async function GET() {
  try {
    const stats = await trialIngestionService.getStats();

    return NextResponse.json({
      success: true,
      data: {
        totalTrials: stats.totalTrials,
        byStatus: stats.trialsByStatus.map(({ overallStatus, _count }) => ({
          status: overallStatus,
          count: _count,
        })),
        recentIngestions: stats.recentLogs.map(log => ({
          id: log.id,
          status: log.status,
          trialsProcessed: log.trialsProcessed,
          trialsNew: log.trialsNew,
          trialsUpdated: log.trialsUpdated,
          startedAt: log.startedAt,
          completedAt: log.completedAt,
        })),
      },
    });
  } catch (error) {
    console.error('Stats fetch error:', error);
    return NextResponse.json(
      {
        success: false,
        error: error instanceof Error ? error.message : 'Unknown error',
      },
      { status: 500 }
    );
  }
}
