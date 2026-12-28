
import { Response, NextFunction } from 'express';

import { AuthRequest } from '../middlewares/auth.middleware';
import { UserRole } from '../constants/roles.enum';

import {
  createFitnessProgress,
  getMemberFitnessProgress,
  getMyFitnessProgress,
  FitnessProgressActor,
  CreateFitnessProgressInput,
} from '../services/fitnessProgress.service';

function getActor(req: AuthRequest): FitnessProgressActor {
  if (!req.user?.userId) {
    throw Object.assign(new Error('Authentication required'), {
      statusCode: 401,
    });
  }

  return {
    userId: req.user.userId,
    role: req.user.role as UserRole,
    branchId: req.user.branchId,
  };
}

/**
 * POST /api/fitness-progress/member/:memberId
 */
export async function createProgress(
  req: AuthRequest,
  res: Response,
  next: NextFunction,
) {
  try {
    const progress = await createFitnessProgress(
      req.params.memberId as string,
      req.body as CreateFitnessProgressInput,
      getActor(req),
    );

    return res.status(201).json({
      success: true,
      message: 'Fitness progress recorded successfully',
      data: progress,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * GET /api/fitness-progress/member/:memberId
 */
export async function getMemberProgress(
  req: AuthRequest,
  res: Response,
  next: NextFunction,
) {
  try {
    const progress = await getMemberFitnessProgress(
      req.params.memberId as string,
      getActor(req),
    );

    return res.status(200).json({
      success: true,
      data: progress,
    });
  } catch (error) {
    next(error);
  }
}

/**
 * GET /api/fitness-progress/me
 */
export async function getMyProgress(
  req: AuthRequest,
  res: Response,
  next: NextFunction,
) {
  try {
    const progress = await getMyFitnessProgress(getActor(req));

    return res.status(200).json({
      success: true,
      data: progress,
    });
  } catch (error) {
    next(error);
  }
}
