import { Response } from 'express';
import { AuthRequest } from '../middlewares/auth.middleware';
import { UserRole } from '../constants/roles.enum';

import {
  createDietPlan,
  getMyDietPlan,
  getMemberDietPlans,
  getDietPlanById,
  updateDietPlan,
  deleteDietPlan,
  getTrainerDietPlans,
  type DietActor,
  type CreateDietPlanInput,
  type UpdateDietPlanInput,
} from '../services/diet.service';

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

const getActor = (req: AuthRequest): DietActor | null => {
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
 * POST /api/diets
 * Create and assign a diet plan.
 */
export const createDietPlanHandler = async (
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

    const input: CreateDietPlanInput = {
      memberId: req.body.memberId,
      memberIds: req.body.memberIds,
      name: req.body.name,
      description: req.body.description,
      startDate: req.body.startDate,
      endDate: req.body.endDate,
      targetNutrition: req.body.targetNutrition,
      days: req.body.days,
    };

    const result = await createDietPlan(input, actor);

    return res.status(201).json({
      success: true,
      message: 'Diet plan created successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Create diet plan error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to create diet plan'),
    });
  }
};

/**
 * GET /api/diets/my-plan
 * Get logged-in member's active diet plan.
 */
export const getMyDietPlanHandler = async (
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

    const result = await getMyDietPlan(actor);

    return res.status(200).json({
      success: true,
      message: result
        ? 'Diet plan fetched successfully'
        : 'No active diet plan found',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Get my diet plan error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to fetch diet plan'),
    });
  }
};

/**
 * GET /api/diets/member/:memberId
 * Get diet plan history for a member.
 */
export const getMemberDietPlansHandler = async (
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

    const result = await getMemberDietPlans(memberId, actor);

    return res.status(200).json({
      success: true,
      message: 'Member diet plans fetched successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Get member diet plans error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to fetch member diet plans'),
    });
  }
};

/**
 * GET /api/diets/:id
 * Get a particular diet plan.
 */
export const getDietPlanByIdHandler = async (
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
        message: 'Invalid diet plan ID',
      });
    }

    const result = await getDietPlanById(planId, actor);

    return res.status(200).json({
      success: true,
      message: 'Diet plan fetched successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Get diet plan error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to fetch diet plan'),
    });
  }
};

/**
 * PUT /api/diets/:id
 * Update an existing diet plan.
 */
export const updateDietPlanHandler = async (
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
        message: 'Invalid diet plan ID',
      });
    }

    const input: UpdateDietPlanInput = {
      memberIds: req.body.memberIds,
      name: req.body.name,
      description: req.body.description,
      startDate: req.body.startDate,
      endDate: req.body.endDate,
      targetNutrition: req.body.targetNutrition,
      days: req.body.days,
    };

    Object.keys(input).forEach((key) => {
      const field = key as keyof UpdateDietPlanInput;

      if (input[field] === undefined) {
        delete input[field];
      }
    });

    const result = await updateDietPlan(planId, input, actor);

    return res.status(200).json({
      success: true,
      message: 'Diet plan updated successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Update diet plan error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to update diet plan'),
    });
  }
};

/**
 * DELETE /api/diets/:id
 * Deactivate a diet plan.
 */
export const deleteDietPlanHandler = async (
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
        message: 'Invalid diet plan ID',
      });
    }

    const result = await deleteDietPlan(planId, actor);

    return res.status(200).json({
      success: true,
      message: 'Diet plan deactivated successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Delete diet plan error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to deactivate diet plan'),
    });
  }
};

/**
 * GET /api/diets/trainer/my-plans
 * Get logged-in trainer's diet plans.
 */
export const getTrainerDietPlansHandler = async (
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

    const result = await getTrainerDietPlans(actor);

    return res.status(200).json({
      success: true,
      message: 'Trainer diet plans fetched successfully',
      data: result,
    });
  } catch (error: unknown) {
    console.error('Get trainer diet plans error:', error);

    return res.status(getErrorStatus(error)).json({
      success: false,
      message: getErrorMessage(error, 'Unable to fetch trainer diet plans'),
    });
  }
};
