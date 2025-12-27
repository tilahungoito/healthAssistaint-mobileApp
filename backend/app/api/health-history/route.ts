import { NextRequest, NextResponse } from 'next/server';
import { verifyAuth } from '@/lib/auth/verify';
import { ensureUserExists } from '@/lib/db/user';
import { PrismaClient } from '@prisma/client';
import { initFirebaseAdmin } from '@/lib/auth/init';

// Initialize Firebase Admin on module load
initFirebaseAdmin();

const prisma = new PrismaClient();

/**
 * GET /api/health-history
 * Get health history for the authenticated user
 */
export async function GET(request: NextRequest) {
  try {
    // Verify authentication
    const authResult = await verifyAuth(request);
    
    if (!authResult) {
      return NextResponse.json(
        { error: 'Authentication required' },
        { status: 401 }
      );
    }

    console.log(`[HealthHistory] Fetching records for user: ${authResult.userId}`);

    // Ensure user exists
    try {
      await ensureUserExists({
        id: authResult.userId,
        email: authResult.email,
        name: authResult.name,
      });
    } catch (userError: any) {
      console.error('[HealthHistory] Error ensuring user exists:', userError.message);
    }

    // Get health records
    const records = await prisma.healthRecord.findMany({
      where: {
        userId: authResult.userId,
      },
      orderBy: {
        createdAt: 'desc',
      },
    });

    // Calculate stats
    const stats = {
      totalRecords: records.length,
      averageConfidence: 0,
      mostCommonCondition: null as string | null,
    };

    if (records.length > 0) {
      const conditionCounts: Record<string, number> = {};
      let totalConfidence = 0;
      let conditionCount = 0;

      records.forEach((record) => {
        const aiResult = record.aiResult as any;
        const conditions = aiResult?.possible_conditions || [];
        
        conditions.forEach((cond: any) => {
          const name = cond.name;
          if (name) {
            conditionCounts[name] = (conditionCounts[name] || 0) + 1;
          }
          if (cond.confidence) {
            totalConfidence += cond.confidence;
            conditionCount++;
          }
        });
      });

      stats.averageConfidence = conditionCount > 0 ? totalConfidence / conditionCount : 0;
      
      const mostCommon = Object.entries(conditionCounts).reduce((a, b) =>
        conditionCounts[a[0]] > conditionCounts[b[0]] ? a : b,
        ['', 0]
      );
      stats.mostCommonCondition = mostCommon[0] || null;
    }

    // Generate pattern analysis
    const patternAnalysis = analyzeHealthPatterns(records);

    // Generate analysis
    const analysis = {
      totalRecords: records.length,
      dateRange: records.length > 0
        ? {
            start: records[records.length - 1].createdAt.toISOString(),
            end: records[0].createdAt.toISOString(),
          }
        : null,
      patterns: patternAnalysis,
    };

    return NextResponse.json({
      records: records.map((record) => {
        // Defensive defaults to avoid nulls breaking mobile JSON parsing
        const safeSymptoms = (record as any).symptoms ?? '';
        const safeUserInput =
          (record as any).userInput ?? safeSymptoms;
        const safeAiResult =
          (record as any).aiResult ?? {};
        const safeModelVersion =
          (record as any).modelVersion ?? 'v1';
        const created =
          (record as any).createdAt instanceof Date
            ? (record as any).createdAt
            : new Date((record as any).createdAt ?? Date.now());

        return {
          id: record.id,
          userId: record.userId,
          symptoms: safeSymptoms,
          userInput: safeUserInput,
          aiResult: safeAiResult,
          modelVersion: safeModelVersion,
          createdAt: created.toISOString(),
        };
      }),
      analysis,
      stats,
    });
  } catch (error: any) {
    console.error('[HealthHistory] Error:', error.message);
    return NextResponse.json(
      {
        error: 'Failed to fetch health history',
        message: error.message,
      },
      { status: 500 }
    );
  }
}
