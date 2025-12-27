import { auth } from '@/lib/auth';
import { verifyFirebaseToken, getFirebaseUser, initializeFirebaseAdmin } from './firebase';
import { initFirebaseAdmin } from './init';

export interface AuthResult {
  userId: string;
  email?: string;
  name?: string;
  authMethod: 'better-auth' | 'firebase';
}

/**
 * Unified authentication helper
 * Supports both Better Auth (web) and Firebase (mobile)
 */
export async function verifyAuth(request: Request): Promise<AuthResult | null> {
  try {
    // Ensure Firebase Admin is initialized
    initFirebaseAdmin();

    // Try Better Auth first (for web app)
    const session = await auth.api.getSession({ headers: request.headers });
    
    if (session?.user) {
      return {
        userId: session.user.id,
        email: session.user.email,
        name: session.user.name || undefined,
        authMethod: 'better-auth',
      };
    }

    // If no Better Auth session, try Firebase token (for mobile app)
    const authHeader = request.headers.get('authorization');
    if (!authHeader || !authHeader.startsWith('Bearer ')) {
      return null;
    }

    const token = authHeader.split('Bearer ')[1];
    if (!token) {
      return null;
    }

    console.log('[Auth] Better Auth session not found, trying Firebase...');
    
    try {
      const decodedToken = await verifyFirebaseToken(token);
      console.log('[Firebase Admin] Token verification successful for user:', decodedToken.uid);

      // Get user details from Firebase
      const firebaseUser = await getFirebaseUser(decodedToken.uid);
      
      return {
        userId: decodedToken.uid,
        email: decodedToken.email || firebaseUser?.email,
        name: decodedToken.name || firebaseUser?.displayName || undefined,
        authMethod: 'firebase',
      };
    } catch (firebaseError: any) {
      console.error('[Auth] Firebase token verification failed:', firebaseError.message);
      return null;
    }
  } catch (error: any) {
    console.error('[Auth] Verification error:', error.message);
    return null;
  }
}

