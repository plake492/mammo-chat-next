/**
 * Get Clinical Trial by NCT ID
 *
 * GET /api/v1/trials/:nctId
 * Returns full details for a specific trial
 */

import type { NextRequest } from 'next/server';
import { NextResponse } from 'next/server';

import { prisma } from '@/lib/prisma';

export const dynamic = 'force-dynamic';

export async function GET(
  request: NextRequest,
  { params }: { params: Promise<{ nctId: string }> }
) {
  try {
    const { nctId } = await params;

    if (!nctId?.startsWith('NCT')) {
      return NextResponse.json(
        {
          success: false,
          error: 'Invalid NCT ID format',
        },
        { status: 400 }
      );
    }

    const trial = await prisma.clinicalTrial.findUnique({
      where: { nctId },
    });

    if (!trial) {
      return NextResponse.json(
        {
          success: false,
          error: 'Trial not found',
        },
        { status: 404 }
      );
    }

    return NextResponse.json({
      success: true,
      data: trial,
    });
  } catch (error) {
    console.error('Trial fetch error:', error);
    return NextResponse.json(
      {
        success: false,
        error: error instanceof Error ? error.message : 'Unknown error',
      },
      { status: 500 }
    );
  }
}
