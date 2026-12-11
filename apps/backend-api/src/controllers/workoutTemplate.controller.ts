
import { Response } from 'express';
import { AuthRequest } from '../middlewares/auth.middleware';
import { UserRole } from '../constants/roles.enum';

import {
  getWorkoutTemplates,
  getWorkoutTemplateById,
  createWorkoutTemplate,
  updateWorkoutTemplate,
  deactivateWorkoutTemplate,
  type WorkoutTemplateActor,
  type CreateWorkoutTemplateInput,
  type UpdateWorkoutTemplateInput,
  type WorkoutTemplateFilters,
} from '../services/workoutTemplate.service';

import type { IWorkoutTemplateDay } from '../models/WorkoutTemplate.model';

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

const getActor = (
  req: AuthRequest,
): WorkoutTemplateActor | null => {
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
 * GET /api/workouts/templates
 * Get visible workout templates.
 *
 * Trainer: Own templates.
 * Branch Admin: Own branch templates (read-only).
 * Super Admin: All branch templates (read-only).
 */
export const getWorkoutTemplatesHandler = async (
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

    const filters: WorkoutTemplateFilters = {
      search: getQueryString(req.query.search),
      page: getQueryString(req.query.page)
        ? Number(req.query.page)
        : undefined,
      limit: getQueryString(req.query.limit)
        ? Number(req.query.limit)
        : undefined,
    };

    const result = await getWorkoutTemplates(actor, filters);

    return res.status(200).json({
      success: true,
      message: 'Workout templates fetched successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Get workout templates error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(
        error,
        'Unable to fetch workout templates',
      ),
    });
  }
};

/**
 * GET /api/workouts/templates/:id
 * Get details of a visible workout template.
 */
export const getWorkoutTemplateByIdHandler = async (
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

    const templateId = req.params.id;

    if (typeof templateId !== 'string') {
      return res.status(400).json({
        success: false,
        message: 'Invalid workout template ID',
      });
    }

    const result = await getWorkoutTemplateById(
      templateId,
      actor,
    );

    return res.status(200).json({
      success: true,
      message: 'Workout template fetched successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Get workout template details error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(
        error,
        'Unable to fetch workout template',
      ),
    });
  }
};

/**
 * POST /api/workouts/templates
 * Create a personal workout template.
 * Only Trainer can create.
 */
export const createWorkoutTemplateHandler = async (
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

    const input: CreateWorkoutTemplateInput = {
      name: req.body.name,
      description: req.body.description,
      days: req.body.days as IWorkoutTemplateDay[],
    };

    const result = await createWorkoutTemplate(input, actor);

    return res.status(201).json({
      success: true,
      message: 'Workout template created successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Create workout template error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(
        error,
        'Unable to create workout template',
      ),
    });
  }
};

/**
 * PUT /api/workouts/templates/:id
 * Update an owned workout template.
 * Only the owning Trainer can update.
 */
export const updateWorkoutTemplateHandler = async (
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

    const templateId = req.params.id;

    if (typeof templateId !== 'string') {
      return res.status(400).json({
        success: false,
        message: 'Invalid workout template ID',
      });
    }

    const input: UpdateWorkoutTemplateInput = {
      name: req.body.name,
      description: req.body.description,
      days: req.body.days as IWorkoutTemplateDay[] | undefined,
    };

    Object.keys(input).forEach((key) => {
      const field = key as keyof UpdateWorkoutTemplateInput;

      if (input[field] === undefined) {
        delete input[field];
      }
    });

    const result = await updateWorkoutTemplate(
      templateId,
      input,
      actor,
    );

    return res.status(200).json({
      success: true,
      message: 'Workout template updated successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Update workout template error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(
        error,
        'Unable to update workout template',
      ),
    });
  }
};

/**
 * DELETE /api/workouts/templates/:id
 * Soft-delete (deactivate) an owned template.
 * Only the owning Trainer can deactivate.
 */
export const deactivateWorkoutTemplateHandler = async (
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

    const templateId = req.params.id;

    if (typeof templateId !== 'string') {
      return res.status(400).json({
        success: false,
        message: 'Invalid workout template ID',
      });
    }

    const result = await deactivateWorkoutTemplate(
      templateId,
      actor,
    );

    return res.status(200).json({
      success: true,
      message: 'Workout template deactivated successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Deactivate workout template error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(
        error,
        'Unable to deactivate workout template',
      ),
    });
  }
};
