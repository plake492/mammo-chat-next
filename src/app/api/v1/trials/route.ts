/**
 * Clinical Trials Search API
 *
 * GET /api/v1/trials
 * Search for clinical trials with filters
 *
 * Query Parameters:
 * - q: Search query (searches title, summary, conditions, keywords)
 * - status: Filter by status (RECRUITING, NOT_YET_RECRUITING, etc.)
 * - phase: Filter by phase (PHASE1, PHASE2, etc.)
 * - minEnrollment: Minimum enrollment count
 * - minRelevance: Minimum relevance score (0-1)
 * - limit: Results per page (default: 20, max: 100)
 * - offset: Pagination offset (default: 0)
 */

import { NextRequest, NextResponse } from 'next/server';
import { prisma } from '@/lib/prisma';

export const dynamic = 'force-dynamic';

export async function GET(request: NextRequest) {
  try {
    const searchParams = request.nextUrl.searchParams;

    // Parse query parameters
    const query = searchParams.get('q') || '';
    const status = searchParams.get('status');
    const phase = searchParams.get('phase');
    const minEnrollment = searchParams.get('minEnrollment')
      ? parseInt(searchParams.get('minEnrollment')!)
      : undefined;
    const minRelevance = searchParams.get('minRelevance')
      ? parseFloat(searchParams.get('minRelevance')!)
      : undefined;
    const limit = Math.min(
      parseInt(searchParams.get('limit') || '20'),
      100
    );
    const offset = parseInt(searchParams.get('offset') || '0');

    // Build where clause
    const where: any = {};

    // Text search
    if (query) {
      where.OR = [
        { briefTitle: { contains: query, mode: 'insensitive' } },
        { officialTitle: { contains: query, mode: 'insensitive' } },
        { briefSummary: { contains: query, mode: 'insensitive' } },
        { conditions: { has: query } },
        { keywords: { has: query } }
      ];
    }

    // Status filter
    if (status) {
      where.overallStatus = status;
    }

    // Phase filter
    if (phase) {
      where.phase = { has: phase };
    }

    // Enrollment filter
    if (minEnrollment !== undefined) {
      where.enrollmentCount = { gte: minEnrollment };
    }

    // Relevance filter
    if (minRelevance !== undefined) {
      where.relevanceScore = { gte: minRelevance };
    }

    // Execute query
    const [trials, totalCount] = await Promise.all([
      prisma.clinicalTrial.findMany({
        where,
        orderBy: [
          { relevanceScore: 'desc' },
          { startDate: 'desc' }
        ],
        take: limit,
        skip: offset,
        select: {
          id: true,
          nctId: true,
          briefTitle: true,
          officialTitle: true,
          overallStatus: true,
          phase: true,
          studyType: true,
          briefSummary: true,
          conditions: true,
          keywords: true,
          enrollmentCount: true,
          startDate: true,
          completionDate: true,
          sex: true,
          minimumAge: true,
          maximumAge: true,
          locations: true,
          organization: true,
          leadSponsor: true,
          relevanceScore: true,
          updatedAt: true
        }
      }),
      prisma.clinicalTrial.count({ where })
    ]);

    return NextResponse.json({
      success: true,
      data: trials,
      pagination: {
        total: totalCount,
        limit,
        offset,
        hasMore: offset + limit < totalCount
      },
      query: {
        q: query || undefined,
        status: status || undefined,
        phase: phase || undefined,
        minEnrollment: minEnrollment || undefined,
        minRelevance: minRelevance || undefined
      }
    });

  } catch (error) {
    console.error('Trial search error:', error);
    return NextResponse.json(
      {
        success: false,
        error: error instanceof Error ? error.message : 'Unknown error'
      },
      { status: 500 }
    );
  }
}
