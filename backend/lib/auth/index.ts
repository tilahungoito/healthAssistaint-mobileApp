// Re-export auth from better-auth if it exists
// This is a placeholder - adjust based on your better-auth setup

export const auth = {
  api: {
    getSession: async ({ headers }: { headers: Headers }) => {
      // This should be replaced with your actual Better Auth implementation
      // For now, return null to fall back to Firebase auth
      return null;
    },
  },
};

// If you're using better-auth, import it like this:
// import { auth } from '@/auth';
// export { auth };




