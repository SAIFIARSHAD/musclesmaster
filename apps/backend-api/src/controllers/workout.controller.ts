
import { Response } from 'express';
import { AuthRequest } from '../middlewares/auth.middleware';
import { UserRole } from '../constants/roles.enum';

import {
  createWorkoutPlan,
  getMyWorkoutPlan,
  getMemberWorkoutPlans,
  updateWorkoutPlan,
  getMyWorkoutProgress,
  updateMyExerciseProgress,
  type UpdateExerciseProgressInput,
  type WorkoutActor,
  type CreateWorkoutPlanInput,
  type UpdateWorkoutPlanInput,
} from '../services/workout.service';
import { error } from 'winston';

const getErrorStatus = (error: unknown, fallback = 500): number => {
  if (typeof error !== 'object' || error === null) {
    return fallback;
  }

  if (
    'statusCode' in error &&
    typeof error.statusCode === 'number'
  ) {
    return error.statusCode;
  }

  return fallback;
};

const getErrorMessage = (
  error: unknown,
  fallback: string,
): string => {
  return error instanceof Error && error.message
    ? error.message
    : fallback;
};

const getActor = (req: AuthRequest): WorkoutActor | null => {
  if (!req.user?.userId) {
    return null;
  }

  return {
    userId: req.user.userId,
    role: req.user.role as UserRole,
    branchId: req.user.branchId,
  };
};

/**
 * POST /api/workouts
 * Create and assign a workout plan.
 */
export const createWorkoutPlanHandler = async (
  req: AuthRequest,
  res: Response,
) => {
  try {
    const actor = getActor(req);

    if (!actor) {
      return res.status(401).json({
        success: false,
        message: 'Unauthorized',
      });
    }

    const input: CreateWorkoutPlanInput = {
      memberId: req.body.memberId,
      name: req.body.name,
      description: req.body.description,
      startDate: req.body.startDate,
      endDate: req.body.endDate,
      days: req.body.days,
    };

    const result = await createWorkoutPlan(input, actor);

    return res.status(201).json({
      success: true,
      message: 'Workout plan created successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Create workout plan error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(
        error,
        'Unable to create workout plan',
      ),
    });
  }
};

/**
 * GET /api/workouts/my-plan
 * Get the logged-in member's active workout plan.
 */
export const getMyWorkoutPlanHandler = async (
  req: AuthRequest,
  res: Response,
) => {
  try {
    const actor = getActor(req);

    if (!actor) {
      return res.status(401).json({
        success: false,
        message: 'Unauthorized',
      });
    }

    const result = await getMyWorkoutPlan(actor);

    return res.status(200).json({
      success: true,
      message: result
        ? 'Workout plan fetched successfully'
        : 'No active workout plan found',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Get my workout plan error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(
        error,
        'Unable to fetch workout plan',
      ),
    });
  }
};

/**
 * GET /api/workouts/member/:memberId
 * Get workout plan history for a member.
 */
export const getMemberWorkoutPlansHandler = async (
  req: AuthRequest,
  res: Response,
) => {
  try {
    const actor = getActor(req);

    if (!actor) {
      return res.status(401).json({
        success: false,
        message: 'Unauthorized',
      });
    }

    const memberId = req.params.memberId;

    if (typeof memberId !== 'string') {
      return res.status(400).json({
        success: false,
        message: 'Invalid member ID',
      });
    }

    const result = await getMemberWorkoutPlans(
      memberId,
      actor,
    );

    return res.status(200).json({
      success: true,
      message: 'Member workout plans fetched successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Get member workout plans error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(
        error,
        'Unable to fetch member workout plans',
      ),
    });
  }
};

/**
 * PUT /api/workouts/:id
 * Update a workout plan.
 */
export const updateWorkoutPlanHandler = async (
  req: AuthRequest,
  res: Response,
) => {
  try {
    const actor = getActor(req);

    if (!actor) {
      return res.status(401).json({
        success: false,
        message: 'Unauthorized',
      });
    }

    const planId = req.params.id;

    if (typeof planId !== 'string') {
      return res.status(400).json({
        success: false,
        message: 'Invalid workout plan ID',
      });
    }

    const input: UpdateWorkoutPlanInput = {
      name: req.body.name,
      description: req.body.description,
      startDate: req.body.startDate,
      endDate: req.body.endDate,
      days: req.body.days,
    };

    Object.keys(input).forEach((key) => {
      const field = key as keyof UpdateWorkoutPlanInput;

      if (input[field] === undefined) {
        delete input[field];
      }
    });

    const result = await updateWorkoutPlan(
      planId,
      input,
      actor,
    );

    return res.status(200).json({
      success: true,
      message: 'Workout plan updated successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Update workout plan error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(
        error,
        'Unable to update workout plan',
      ),
    });
  }
};

getErrorMessage(error, 'Unable to process request')
export async function getMyWorkoutProgressHandler(
  req: AuthRequest,
  res: Response,
) {
  try {
    const actor = getActor(req);

    if (!actor) {
      return res.status(401).json({
        success: false,
        message: 'Unauthorized',
      });
    }

    const sessionDate = String(req.query.sessionDate ?? '');

    const progress = await getMyWorkoutProgress(actor, sessionDate);

    return res.status(200).json({
      success: true,
      message: 'Workout progress fetched successfully',
      data: progress,
    });
  } catch (error) {
    console.error('Get workout progress error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to fetch workout progress'),
    });
  }
}

export async function updateMyExerciseProgressHandler(
  req: AuthRequest,
  res: Response,
) {
  try {
    const actor = getActor(req);

    if (!actor) {
      return res.status(401).json({
        success: false,
        message: 'Unauthorized',
      });
    }

    const data = req.body as UpdateExerciseProgressInput;

    const progress = await updateMyExerciseProgress(actor, data);

    return res.status(200).json({
      success: true,
      message: 'Exercise progress updated successfully',
      data: progress,
    });
  } catch (error) {
    console.error('Update workout progress error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to update workout progress'),
    });
  }
}
