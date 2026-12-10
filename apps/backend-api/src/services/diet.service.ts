
import mongoose from 'mongoose';

import { Member, MemberStatus } from '../models/Member.model';
import { User } from '../models/User.model';
import { UserRole } from '../constants/roles.enum';

import {
  DietPlan,
  DietPlanStatus,
  IDietDay,
  IDietNutrition,
} from '../models/DietPlan.model';

export interface DietActor {
  userId: string;
  role: UserRole;
  branchId?: string;
}

export type CreateDietDayInput = Omit<IDietDay, 'nutritionSummary'> & {
  nutritionSummary?: IDietNutrition;
};

export interface CreateDietPlanInput {
  memberId: string;
  name: string;
  description?: string;
  startDate: string | Date;
  endDate?: string | Date;
  targetNutrition?: IDietNutrition;
  days: CreateDietDayInput[];
}

export interface UpdateDietPlanInput {
  name?: string;
  description?: string;
  startDate?: string | Date;
  endDate?: string | Date;
  targetNutrition?: IDietNutrition;
  days?: CreateDietDayInput[];
}

function fail(message: string, statusCode: number): never {
  throw Object.assign(new Error(message), { statusCode });
}

function validateObjectId(id: string, label: string): void {
  if (!mongoose.isValidObjectId(id)) {
    fail(`Invalid ${label}`, 400);
  }
}

function requireBranchId(value?: string): string {
  if (!value || !mongoose.isValidObjectId(value)) {
    return fail('A valid branch ID is required', 400);
  }

  return value;
}

function validateDateRange(
  startDate: Date,
  endDate?: Date,
): void {
  if (Number.isNaN(startDate.getTime())) {
    fail('Invalid diet plan start date', 400);
  }

  if (endDate) {
    if (Number.isNaN(endDate.getTime())) {
      fail('Invalid diet plan end date', 400);
    }

    if (endDate.getTime() < startDate.getTime()) {
      fail('End date cannot be before start date', 400);
    }
  }
}

const emptyNutrition = (): IDietNutrition => ({
  calories: 0,
  protein: 0,
  carbs: 0,
  fat: 0,
});

/**
 * Calculate daily nutrition from all food items.
 * Client-provided nutritionSummary is never trusted.
 */
function calculateDayNutrition(
  day: CreateDietDayInput,
): IDietNutrition {
  const summary = emptyNutrition();

  for (const meal of day.meals) {
    for (const food of meal.foodItems) {
      summary.calories += food.calories;
      summary.protein += food.protein;
      summary.carbs += food.carbs;
      summary.fat += food.fat;
    }
  }

  return {
    calories: Number(summary.calories.toFixed(2)),
    protein: Number(summary.protein.toFixed(2)),
    carbs: Number(summary.carbs.toFixed(2)),
    fat: Number(summary.fat.toFixed(2)),
  };
}

/**
 * Prepare diet days with server-calculated nutrition summaries.
 */
function prepareDietDays(
  days: CreateDietDayInput[],
): IDietDay[] {
  return days.map((day) => ({
    ...day,
    nutritionSummary: calculateDayNutrition(day),
  }));
}

/**
 * Verify whether an actor can manage a particular member.
 *
 * SUPER_ADMIN: Any branch.
 * BRANCH_ADMIN: Own branch only.
 * TRAINER: Only members assigned to that trainer.
 */
async function getAuthorizedMember(
  memberId: string,
  actor: DietActor,
) {
  validateObjectId(memberId, 'member ID');

  const member = await Member.findById(memberId);

  if (!member) {
    return fail('Member not found', 404);
  }

  if (member.status !== MemberStatus.ACTIVE) {
    return fail('Diet plans can only be assigned to active members', 400);
  }

  if (actor.role === UserRole.SUPER_ADMIN) {
    // Super Admin can manage members across branches.
  } else if (actor.role === UserRole.BRANCH_ADMIN) {
    const branchId = requireBranchId(actor.branchId);

    if (String(member.branchId) !== branchId) {
      return fail(
        'You can manage members from your assigned branch only',
        403,
      );
    }
  } else if (actor.role === UserRole.TRAINER) {
    const branchId = requireBranchId(actor.branchId);

    if (String(member.branchId) !== branchId) {
      return fail('You cannot access members from another branch', 403);
    }

    if (String(member.trainerId) !== actor.userId) {
      return fail(
        'You can manage only members assigned to you',
        403,
      );
    }
  } else {
    return fail('Access denied', 403);
  }

  if (!member.trainerId) {
    return fail(
      'Please assign a trainer to this member before creating a diet plan',
      400,
    );
  }

  const trainer = await User.findOne({
    _id: member.trainerId,
    role: UserRole.TRAINER,
    branchId: String(member.branchId),
    isActive: true,
  }).select('_id');

  if (!trainer) {
    return fail(
      'The assigned trainer is unavailable. Please assign an active trainer',
      400,
    );
  }

  return member;
}

/**
 * Verify access to an existing diet plan.
 */
async function getAuthorizedDietPlan(
  planId: string,
  actor: DietActor,
) {
  validateObjectId(planId, 'diet plan ID');

  const plan = await DietPlan.findById(planId);

  if (!plan) {
    return fail('Diet plan not found', 404);
  }

  const member = await Member.findById(plan.memberId);

  if (!member) {
    return fail('Member not found', 404);
  }

  if (actor.role === UserRole.SUPER_ADMIN) {
    // All branches are accessible.
  } else if (actor.role === UserRole.BRANCH_ADMIN) {
    const branchId = requireBranchId(actor.branchId);

    if (String(plan.branchId) !== branchId) {
      return fail('You cannot access this branch diet plan', 403);
    }
  } else if (actor.role === UserRole.TRAINER) {
    const branchId = requireBranchId(actor.branchId);

    if (
      String(plan.branchId) !== branchId ||
      String(plan.trainerId) !== actor.userId ||
      String(member.trainerId) !== actor.userId
    ) {
      return fail(
        'You can manage only diet plans of your assigned members',
        403,
      );
    }
  } else {
    return fail('Access denied', 403);
  }

  return plan;
}

/**
 * Create and assign a diet plan.
 *
 * Trainer and branch are derived from the member record.
 * Previous active diet plans are deactivated.
 */
export async function createDietPlan(
  data: CreateDietPlanInput,
  actor: DietActor,
) {
  const member = await getAuthorizedMember(data.memberId, actor);

  const startDate = new Date(data.startDate);
  const endDate = data.endDate
    ? new Date(data.endDate)
    : undefined;

  validateDateRange(startDate, endDate);

  const session = await mongoose.startSession();

  try {
    let createdPlan: unknown = null;

    await session.withTransaction(async () => {
      await DietPlan.updateMany(
        {
          memberId: member._id,
          status: DietPlanStatus.ACTIVE,
        },
        {
          $set: {
            status: DietPlanStatus.INACTIVE,
          },
        },
        { session },
      );

      const plan = new DietPlan({
        memberId: member._id,
        trainerId: member.trainerId,
        branchId: member.branchId,
        name: data.name.trim(),
        description: data.description?.trim(),
        startDate,
        endDate,
        targetNutrition: data.targetNutrition ?? emptyNutrition(),
        days: prepareDietDays(data.days),
        status: DietPlanStatus.ACTIVE,
      });

      await plan.save({ session });

      createdPlan = plan.toObject();
    });

    if (!createdPlan) {
      throw new Error('Diet plan could not be created');
    }

    return createdPlan;
  } finally {
    await session.endSession();
  }
}

/**
 * Get the logged-in member's active diet plan.
 */
export async function getMyDietPlan(actor: DietActor) {
  if (actor.role !== UserRole.MEMBER) {
    return fail('Only members can access this endpoint', 403);
  }

  const member = await Member.findOne({
    userId: actor.userId,
  });

  if (!member) {
    return fail('Member profile not found', 404);
  }

  const plan = await DietPlan.findOne({
    memberId: member._id,
    status: DietPlanStatus.ACTIVE,
  })
    .sort({ startDate: -1, createdAt: -1 })
    .populate('trainerId', 'name email mobile');

  if (!plan) {
    return null;
  }

  return plan;
}

/**
 * Get diet plan history for a member.
 */
export async function getMemberDietPlans(
  memberId: string,
  actor: DietActor,
) {
  await getAuthorizedMember(memberId, actor);

  const plans = await DietPlan.find({
    memberId: new mongoose.Types.ObjectId(memberId),
  })
    .sort({ startDate: -1, createdAt: -1 })
    .populate('trainerId', 'name email mobile');

  return plans;
}

/**
 * Get a particular diet plan by ID.
 */
export async function getDietPlanById(
  planId: string,
  actor: DietActor,
) {
  const plan = await getAuthorizedDietPlan(planId, actor);

  await plan.populate('trainerId', 'name email mobile');

  return plan;
}

/**
 * Update an existing diet plan.
 */
export async function updateDietPlan(
  planId: string,
  data: UpdateDietPlanInput,
  actor: DietActor,
) {
  const plan = await getAuthorizedDietPlan(planId, actor);

  if (plan.status === DietPlanStatus.COMPLETED) {
    return fail('Completed diet plans cannot be updated', 400);
  }

  const startDate =
    data.startDate !== undefined
      ? new Date(data.startDate)
      : plan.startDate;

  const endDate =
    data.endDate !== undefined
      ? new Date(data.endDate)
      : plan.endDate;

  validateDateRange(startDate, endDate);

  if (data.name !== undefined) {
    plan.name = data.name.trim();
  }

  if (data.description !== undefined) {
    plan.description = data.description.trim();
  }

  if (data.startDate !== undefined) {
    plan.startDate = startDate;
  }

  if (data.endDate !== undefined) {
    plan.endDate = endDate;
  }

  if (data.targetNutrition !== undefined) {
    plan.set('targetNutrition', data.targetNutrition);
  }

  if (data.days !== undefined) {
    plan.set('days', prepareDietDays(data.days));
  }

  await plan.save();

  return plan;
}

/**
 * Deactivate an existing diet plan.
 * Historical records are preserved.
 */
export async function deleteDietPlan(
  planId: string,
  actor: DietActor,
) {
  const plan = await getAuthorizedDietPlan(planId, actor);

  if (plan.status === DietPlanStatus.COMPLETED) {
    return fail('Completed diet plans cannot be deactivated', 400);
  }

  plan.status = DietPlanStatus.INACTIVE;

  await plan.save();

  return plan;
}

/**
 * Get diet plans assigned to the logged-in trainer.
 */
export async function getTrainerDietPlans(actor: DietActor) {
  if (actor.role !== UserRole.TRAINER) {
    return fail('Only trainers can access this endpoint', 403);
  }

  const branchId = requireBranchId(actor.branchId);

  const plans = await DietPlan.find({
    trainerId: actor.userId,
    branchId,
  })
    .sort({ createdAt: -1 })
    .populate('memberId', 'name email mobile')
    .populate('trainerId', 'name email mobile');

  return plans;
}
