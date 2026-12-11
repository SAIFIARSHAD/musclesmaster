
import { Response } from 'express';
import { AuthRequest } from '../middlewares/auth.middleware';
import { UserRole } from '../constants/roles.enum';

import {
  getExercises,
  getExerciseById,
  createExercise,
  updateExercise,
  updateExerciseStatus,
  type ExerciseActor,
  type CreateExerciseInput,
  type UpdateExerciseInput,
  type ExerciseFilters,
} from '../services/exercise.service';

const getErrorStatus = (error: unknown, fallback = 500): number => {
  if (typeof error !== 'object' || error === null) {
    return fallback;
  }

  if ('statusCode' in error && typeof error.statusCode === 'number') {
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

const getActor = (req: AuthRequest): ExerciseActor | null => {
  if (!req.user?.userId) {
    return null;
  }

  return {
    userId: req.user.userId,
    role: req.user.role as UserRole,
    branchId: req.user.branchId,
  };
};

const getQueryString = (value: unknown): string | undefined => {
  return typeof value === 'string' ? value.trim() : undefined;
};

/**
 * GET /api/workouts/exercises
 * Get visible exercises with search and filters.
 */
export const getExercisesHandler = async (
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

    const filters: ExerciseFilters = {
      search: getQueryString(req.query.search),
      category: getQueryString(req.query.category),
      muscleGroup: getQueryString(req.query.muscleGroup),
      equipment: getQueryString(req.query.equipment),
      page: getQueryString(req.query.page)
        ? Number(req.query.page)
        : undefined,
      limit: getQueryString(req.query.limit)
        ? Number(req.query.limit)
        : undefined,
    };

    const result = await getExercises(actor, filters);

    return res.status(200).json({
      success: true,
      message: 'Exercises fetched successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Get exercises error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to fetch exercises'),
    });
  }
};

/**
 * GET /api/workouts/exercises/:id
 * Get exercise details.
 */
export const getExerciseByIdHandler = async (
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

    const exerciseId = req.params.id;

    if (typeof exerciseId !== 'string') {
      return res.status(400).json({
        success: false,
        message: 'Invalid exercise ID',
      });
    }

    const result = await getExerciseById(exerciseId, actor);

    return res.status(200).json({
      success: true,
      message: 'Exercise fetched successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Get exercise details error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to fetch exercise'),
    });
  }
};

/**
 * POST /api/workouts/exercises
 * Create a common or branch-specific exercise.
 */
export const createExerciseHandler = async (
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

    const input: CreateExerciseInput = {
      name: req.body.name,
      description: req.body.description,
      category: req.body.category,
      muscleGroup: req.body.muscleGroup,
      equipment: req.body.equipment,
      instructions: req.body.instructions,
      imageUrl: req.body.imageUrl,
    };

    const result = await createExercise(input, actor);

    return res.status(201).json({
      success: true,
      message: 'Exercise created successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Create exercise error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to create exercise'),
    });
  }
};

/**
 * PUT /api/workouts/exercises/:id
 * Update an exercise.
 */
export const updateExerciseHandler = async (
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

    const exerciseId = req.params.id;

    if (typeof exerciseId !== 'string') {
      return res.status(400).json({
        success: false,
        message: 'Invalid exercise ID',
      });
    }

    const input: UpdateExerciseInput = {
      name: req.body.name,
      description: req.body.description,
      category: req.body.category,
      muscleGroup: req.body.muscleGroup,
      equipment: req.body.equipment,
      instructions: req.body.instructions,
      imageUrl: req.body.imageUrl,
    };

    Object.keys(input).forEach((key) => {
      const field = key as keyof UpdateExerciseInput;

      if (input[field] === undefined) {
        delete input[field];
      }
    });

    const result = await updateExercise(exerciseId, input, actor);

    return res.status(200).json({
      success: true,
      message: 'Exercise updated successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Update exercise error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to update exercise'),
    });
  }
};

/**
 * PATCH /api/workouts/exercises/:id/status
 * Activate or deactivate an exercise.
 */
export const updateExerciseStatusHandler = async (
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

    const exerciseId = req.params.id;

    if (typeof exerciseId !== 'string') {
      return res.status(400).json({
        success: false,
        message: 'Invalid exercise ID',
      });
    }

    if (typeof req.body.isActive !== 'boolean') {
      return res.status(400).json({
        success: false,
        message: 'isActive must be a boolean',
      });
    }

    const result = await updateExerciseStatus(
      exerciseId,
      req.body.isActive,
      actor,
    );

    return res.status(200).json({
      success: true,
      message: `Exercise ${req.body.isActive ? 'activated' : 'deactivated'} successfully`,
      data: result,
    });
  } catch (error: unknown) {
    console.error('Update exercise status error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to update exercise status'),
    });
  }
};
