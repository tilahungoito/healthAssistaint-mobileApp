import { NextRequest, NextResponse } from 'next/server';
import { verifyAuth } from '@/lib/auth/verify';
import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

/**
 * DELETE /api/health-history/[id]
 * Delete a health record
 */
export async function DELETE(
  request: NextRequest,
  { params }: { params: { id: string } }
) {
  try {
    const authResult = await verifyAuth(request);
    
    if (!authResult) {
      return NextResponse.json(
        { error: 'Authentication required' },
        { status: 401 }
      );
    }

    const recordId = params.id;

    // Verify ownership
    const record = await prisma.healthRecord.findUnique({
      where: { id: recordId },
    });

    if (!record) {
      return NextResponse.json(
        { error: 'Record not found' },
        { status: 404 }
      );
    }

    if (record.userId !== authResult.userId) {
      return NextResponse.json(
        { error: 'Unauthorized' },
        { status: 403 }
      );
    }

    await prisma.healthRecord.delete({
      where: { id: recordId },
    });

    return NextResponse.json({ success: true });
  } catch (error: any) {
    console.error('[HealthHistory] Delete error:', error.message);
    return NextResponse.json(
      {
        error: 'Failed to delete record',
        message: error.message,
      },
      { status: 500 }
    );
  }
}




