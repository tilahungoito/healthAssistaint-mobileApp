import { NextRequest, NextResponse } from 'next/server';
import { verifyAuth } from '@/lib/auth/verify';
import { ensureUserExists } from '@/lib/db/user';
import { PrismaClient } from '@prisma/client';
import { initFirebaseAdmin } from '@/lib/auth/init';

// Initialize Firebase Admin on module load
initFirebaseAdmin();

const prisma = new PrismaClient();

// Initialize Groq client
async function getGroqClient() {
  const { Groq } = await import('groq-sdk');
  const apiKey = process.env.GROQ_API_KEY;
  
  if (!apiKey) {
    throw new Error('GROQ_API_KEY is not set');
  }
  
  return new Groq({ apiKey });
}

export async function POST(request: NextRequest) {
  try {
    // Verify authentication
    const authResult = await verifyAuth(request);
    
    if (!authResult) {
      return NextResponse.json(
        { error: 'Authentication required' },
        { status: 401 }
      );
    }

    console.log(`[Analyze] Authenticated user: ${authResult.userId} (${authResult.authMethod})`);

    // Ensure user exists in database
    try {
      await ensureUserExists({
        id: authResult.userId,
        email: authResult.email,
        name: authResult.name,
        betterAuthId: authResult.authMethod === 'better-auth' ? authResult.userId : undefined,
      });
    } catch (userError: any) {
      console.error('[Analyze] Error ensuring user exists:', userError.message);
      // Continue anyway - don't fail the request if user creation fails
    }

    // Parse request body
    const body = await request.json();
    const { userInput, additionalContext, language = 'en' } = body;

    if (!userInput) {
      return NextResponse.json(
        { error: 'userInput is required' },
        { status: 400 }
      );
    }

    // Prepare prompt with truncation to avoid Groq 413 errors
    const MAX_INPUT_LEN = 1200; // characters
    const MAX_CONTEXT_LEN = 1200; // characters
    const safeUserInput =
      typeof userInput === 'string' && userInput.length > MAX_INPUT_LEN
        ? `${userInput.slice(0, MAX_INPUT_LEN)}...`
        : userInput;
    const safeContextRaw =
      additionalContext ? JSON.stringify(additionalContext) : '';
    const safeContext =
      safeContextRaw.length > MAX_CONTEXT_LEN
        ? `${safeContextRaw.slice(0, MAX_CONTEXT_LEN)}...`
        : safeContextRaw;

    // Get AI analysis from Groq
    const groq = await getGroqClient();
    const model = process.env.GROQ_MODEL || 'llama-3.1-70b-versatile';

    const prompt = `You are a medical AI assistant. Analyze the following symptoms and provide:
1. Possible conditions (with confidence scores)
2. Urgency level (low, medium, high, critical)
3. Recommended actions
4. When to seek immediate medical attention

User input: ${safeUserInput}
${safeContext ? `Additional context: ${safeContext}` : ''}

Provide your analysis in JSON format with the following structure:
{
  "possible_conditions": [
    {"name": "condition name", "confidence": 0.0-1.0, "description": "brief description"}
  ],
  "urgency": "low|medium|high|critical",
  "recommendations": ["action 1", "action 2"],
  "seek_immediate_care_if": ["symptom 1", "symptom 2"],
  "summary": "brief summary"
}`;

    const completion = await groq.chat.completions.create({
      messages: [
        {
          role: 'system',
          content: 'You are a helpful medical AI assistant. Always provide accurate, evidence-based medical information. Always remind users that this is not a substitute for professional medical advice.',
        },
        {
          role: 'user',
          content: prompt,
        },
      ],
      model,
      temperature: 0.7,
      // Keep conservative to avoid exceeding TPM limits
      max_tokens: 1000,
    });

    const aiResponse = completion.choices[0]?.message?.content || '{}';
    let aiResult: any;

    try {
      // Try to parse as JSON
      aiResult = JSON.parse(aiResponse);
    } catch {
      // If not JSON, create a structured response
      aiResult = {
        summary: aiResponse,
        possible_conditions: [],
        urgency: 'medium',
        recommendations: ['Consult with a healthcare professional'],
        seek_immediate_care_if: [],
      };
    }

    // Create health analysis result
    const analysis = {
      possible_conditions: aiResult.possible_conditions || [],
      urgency: aiResult.urgency || 'medium',
      recommendations: aiResult.recommendations || [],
      seek_immediate_care_if: aiResult.seek_immediate_care_if || [],
      summary: aiResult.summary || aiResponse,
      model_version: 'v1',
      timestamp: new Date().toISOString(),
    };

    // Save health record to database
    let savedRecordId: string | null = null;
    try {
      const healthRecord = await prisma.healthRecord.create({
        data: {
          userId: authResult.userId,
          symptoms: userInput,
          userInput: userInput,
          aiResult: analysis,
          modelVersion: 'v1',
          createdAt: new Date(),
        },
      });
      savedRecordId = healthRecord.id;
      console.log(`[Analyze] Saved health record: ${savedRecordId} for user: ${authResult.userId}`);
    } catch (saveError: any) {
      console.error('[Analyze] Error saving health record:', saveError.message);
      // Don't fail the request if save fails - analysis is more important
      console.warn('[Analyze] Continuing without saving record');
    }

    return NextResponse.json({
      analysis,
      recordId: savedRecordId,
      saved: savedRecordId !== null,
    });
  } catch (error: any) {
    console.error('[Analyze] Error:', error.message);
    console.error('[Analyze] Stack:', error.stack);

    return NextResponse.json(
      {
        error: 'Failed to analyze symptoms',
        message: error.message,
      },
      { status: 500 }
    );
  }
}

