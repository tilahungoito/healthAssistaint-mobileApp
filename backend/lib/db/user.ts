import { PrismaClient } from '@prisma/client';

const prisma = new PrismaClient();

export interface CreateUserData {
  id: string;
  betterAuthId?: string;
  email?: string;
  name?: string;
}

/**
 * Ensure user exists in database
 * Creates user if they don't exist, updates if they do
 */
export async function ensureUserExists(data: CreateUserData): Promise<void> {
  try {
    const existingUser = await prisma.user.findUnique({
      where: { id: data.id },
    });

    if (existingUser) {
      // Update user if email or name changed
      if (data.email || data.name) {
        await prisma.user.update({
          where: { id: data.id },
          data: {
            email: data.email || existingUser.email,
            name: data.name || existingUser.name,
            updatedAt: new Date(),
          },
        });
        console.log(`[DB] Updated user: ${data.id}`);
      }
      return;
    }

    // Create new user
    await prisma.user.create({
      data: {
        id: data.id,
        betterAuthId: data.betterAuthId || data.id,
        email: data.email,
        name: data.name,
        createdAt: new Date(),
        updatedAt: new Date(),
      },
    });

    console.log(`[DB] Created new user: ${data.id}`);
  } catch (error: any) {
    console.error('[DB] Error ensuring user exists:', error.message);
    throw error;
  }
}

/**
 * Get user by ID
 */
export async function getUserById(userId: string) {
  try {
    return await prisma.user.findUnique({
      where: { id: userId },
    });
  } catch (error: any) {
    console.error('[DB] Error getting user:', error.message);
    return null;
  }
}




