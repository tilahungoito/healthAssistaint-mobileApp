import * as admin from 'firebase-admin';

let firebaseAdmin: admin.app.App | null = null;

/**
 * Initialize Firebase Admin SDK
 * Handles the private key encoding issue by replacing escaped newlines
 */
export function initializeFirebaseAdmin(): admin.app.App {
  if (firebaseAdmin) {
    return firebaseAdmin;
  }

  try {
    const projectId = process.env.FIREBASE_PROJECT_ID;
    const clientEmail = process.env.FIREBASE_CLIENT_EMAIL;
    let privateKey = process.env.FIREBASE_PRIVATE_KEY;

    if (!projectId || !clientEmail || !privateKey) {
      console.warn('[Firebase Admin] Missing Firebase credentials. Firebase authentication will not work.');
      console.warn('[Firebase Admin] Required: FIREBASE_PROJECT_ID, FIREBASE_CLIENT_EMAIL, FIREBASE_PRIVATE_KEY');
      throw new Error('Missing Firebase credentials');
    }

    // Fix private key encoding - replace escaped newlines with actual newlines
    // This handles the "error:1E08010C:DECODER routines::unsupported" error
    if (privateKey.includes('\\n')) {
      privateKey = privateKey.replace(/\\n/g, '\n');
    }

    // Remove any extra quotes that might be around the key
    privateKey = privateKey.trim();
    if (privateKey.startsWith('"') && privateKey.endsWith('"')) {
      privateKey = privateKey.slice(1, -1);
    }
    if (privateKey.startsWith("'") && privateKey.endsWith("'")) {
      privateKey = privateKey.slice(1, -1);
    }

    // Ensure the private key has proper formatting
    if (!privateKey.includes('BEGIN PRIVATE KEY')) {
      throw new Error('Invalid private key format - must include BEGIN PRIVATE KEY');
    }

    if (!privateKey.includes('END PRIVATE KEY')) {
      throw new Error('Invalid private key format - must include END PRIVATE KEY');
    }

    // Initialize with explicit credentials (don't use default credentials)
    firebaseAdmin = admin.initializeApp({
      credential: admin.credential.cert({
        projectId,
        clientEmail,
        privateKey,
      }),
      // Explicitly set project ID to avoid default credentials lookup
      projectId,
    }, 'health-assistant-firebase-admin');

    console.log('[Firebase Admin] Initialized successfully with service account');
    return firebaseAdmin;
  } catch (error: any) {
    console.error('[Firebase Admin] Initialization error:', error.message);
    console.error('[Firebase Admin] Error details:', error);
    
    // Provide helpful error message
    if (error.message?.includes('default credentials')) {
      console.error('[Firebase Admin] Make sure FIREBASE_PRIVATE_KEY is set in .env.local');
      console.error('[Firebase Admin] Format: FIREBASE_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\\n...\\n-----END PRIVATE KEY-----\\n"');
    }
    
    throw error;
  }
}

/**
 * Verify Firebase ID token and return decoded token
 */
export async function verifyFirebaseToken(idToken: string): Promise<admin.auth.DecodedIdToken> {
  try {
    if (!firebaseAdmin) {
      initializeFirebaseAdmin();
    }

    if (!firebaseAdmin) {
      throw new Error('Firebase Admin not initialized');
    }

    const decodedToken = await firebaseAdmin.auth().verifyIdToken(idToken);
    return decodedToken;
  } catch (error: any) {
    console.error('[Firebase Admin] Token verification error:', error.message);
    throw new Error(`Invalid Firebase token: ${error.message}`);
  }
}

/**
 * Get user information from Firebase
 */
export async function getFirebaseUser(uid: string): Promise<admin.auth.UserRecord | null> {
  try {
    if (!firebaseAdmin) {
      try {
        initializeFirebaseAdmin();
      } catch (initError: any) {
        console.error('[Firebase Admin] Failed to initialize:', initError.message);
        return null;
      }
    }

    if (!firebaseAdmin) {
      console.error('[Firebase Admin] Firebase Admin not initialized');
      return null;
    }

    const user = await firebaseAdmin.auth().getUser(uid);
    return user;
  } catch (error: any) {
    console.error('[Firebase Admin] Credential error getting user. Please check your FIREBASE_PRIVATE_KEY is valid.');
    console.error('[Firebase Admin] Error details:', error.message);
    
    // If it's a credential error, try to reinitialize
    if (error.message?.includes('credential') || error.message?.includes('default credentials')) {
      console.warn('[Firebase Admin] Attempting to reinitialize...');
      firebaseAdmin = null;
      try {
        initializeFirebaseAdmin();
        if (firebaseAdmin) {
          return await firebaseAdmin.auth().getUser(uid);
        }
      } catch (reinitError: any) {
        console.error('[Firebase Admin] Reinitialization failed:', reinitError.message);
      }
    }
    
    return null;
  }
}

