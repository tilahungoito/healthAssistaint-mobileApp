/**
 * Initialize Firebase Admin on server startup
 * This ensures Firebase Admin is ready before any requests come in
 */
import { initializeFirebaseAdmin } from './firebase';

let initialized = false;

export function initFirebaseAdmin() {
  if (initialized) {
    return;
  }

  try {
    // Only initialize if credentials are available
    if (
      process.env.FIREBASE_PROJECT_ID &&
      process.env.FIREBASE_CLIENT_EMAIL &&
      process.env.FIREBASE_PRIVATE_KEY
    ) {
      initializeFirebaseAdmin();
      initialized = true;
      console.log('[Firebase Admin] Auto-initialized on startup');
    } else {
      console.warn('[Firebase Admin] Credentials not found, skipping initialization');
      console.warn('[Firebase Admin] Firebase auth will not work until credentials are set');
    }
  } catch (error: any) {
    console.error('[Firebase Admin] Failed to auto-initialize:', error.message);
    // Don't throw - allow server to start even if Firebase fails
  }
}

// Auto-initialize on module load (for Next.js)
if (typeof window === 'undefined') {
  // Only run on server side
  initFirebaseAdmin();
}




