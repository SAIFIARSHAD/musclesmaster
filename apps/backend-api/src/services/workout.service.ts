
import mongoose from 'mongoose';

import { Member, MemberStatus } from '../models/Member.model';
import { User } from '../models/User.model';
import { UserRole } from '../constants/roles.enum';
import { WorkoutProgress } from '../models/WorkoutProgress.model';


import {
  WorkoutPlan,
  WorkoutPlanStatus,
  IWorkoutDay,
} from '../models/WorkoutPlan.model';

export interface WorkoutActor {
  userId: string;
  role: UserRole;
  branchId?: string;
}

export interface CreateWorkoutPlanInput {
  memberId: string;
  name: string;
  description?: string;
  startDate: string | Date;
  endDate?: string | Date;
  days: IWorkoutDay[];
}

export interface UpdateWorkoutPlanInput {
  name?: string;
  description?: string;
  startDate?: string | Date;
  endDate?: string | Date;
  days?: IWorkoutDay[];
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
    fail('Invalid workout start date', 400);
  }

  if (endDate) {
    if (Number.isNaN(endDate.getTime())) {
      fail('Invalid workout end date', 400);
    }

    if (endDate.getTime() < startDate.getTime()) {
      fail('End date cannot be before start date', 400);
    }
  }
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
  actor: WorkoutActor,
) {
  validateObjectId(memberId, 'member ID');

  const member = await Member.findById(memberId);

  if (!member) {
    return fail('Member not found', 404);
  }

  if (member.status !== MemberStatus.ACTIVE) {
    return fail('Workout plans can only be assigned to active members', 400);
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

  // A workout plan must have an assigned active trainer.
  if (!member.trainerId) {
    return fail(
      'Please assign a trainer to this member before creating a workout plan',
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
 * Verify access to an existing workout plan.
 */
async function getAuthorizedWorkoutPlan(
  planId: string,
  actor: WorkoutActor,
) {
  validateObjectId(planId, 'workout plan ID');

  const plan = await WorkoutPlan.findById(planId);

  if (!plan) {
    return fail('Workout plan not found', 404);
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
      return fail('You cannot access this branch workout plan', 403);
    }
  } else if (actor.role === UserRole.TRAINER) {
    const branchId = requireBranchId(actor.branchId);

    if (
      String(plan.branchId) !== branchId ||
      String(plan.trainerId) !== actor.userId ||
      String(member.trainerId) !== actor.userId
    ) {
      return fail(
        'You can manage only workout plans of your assigned members',
        403,
      );
    }
  } else {
    return fail('Access denied', 403);
  }

  return plan;
}

/**
 * Create and assign a workout plan.
 *
 * The trainer and branch are derived from the member record.
 * Any previously active workout plan for that member is deactivated.
 */
export async function createWorkoutPlan(
  data: CreateWorkoutPlanInput,
  actor: WorkoutActor,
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
      // Deactivate previous active plans.
      await WorkoutPlan.updateMany(
        {
          memberId: member._id,
          status: WorkoutPlanStatus.ACTIVE,
        },
        {
          $set: {
            status: WorkoutPlanStatus.INACTIVE,
          },
        },
        { session },
      );

      const plan = new WorkoutPlan({
        memberId: member._id,
        trainerId: member.trainerId,
        branchId: member.branchId,
        name: data.name.trim(),
        description: data.description?.trim(),
        startDate,
        endDate,
        days: data.days,
        status: WorkoutPlanStatus.ACTIVE,
      });

      await plan.save({ session });

      createdPlan = plan.toObject();
    });

    if (!createdPlan) {
      throw new Error('Workout plan could not be created');
    }

    return createdPlan;
  } finally {
    await session.endSession();
  }
}

/**
 * Get the currently logged-in member's active workout plan.
 */
export async function getMyWorkoutPlan(actor: WorkoutActor) {
  if (actor.role !== UserRole.MEMBER) {
    return fail('Only members can access this endpoint', 403);
  }

  const member = await Member.findOne({
    userId: actor.userId,
  });

  if (!member) {
    return fail('Member profile not found', 404);
  }

  const plan = await WorkoutPlan.findOne({
    memberId: member._id,
    status: WorkoutPlanStatus.ACTIVE,
  })
    .sort({ startDate: -1, createdAt: -1 })
    .populate('trainerId', 'name email mobile');

  if (!plan) {
    return null;
  }

  return plan;
}

/**
 * Get workout plan history for a member.
 * Only Super Admin, Branch Admin and assigned Trainer can access it.
 */
export async function getMemberWorkoutPlans(
  memberId: string,
  actor: WorkoutActor,
) {
  await getAuthorizedMember(memberId, actor);

  const plans = await WorkoutPlan.find({
    memberId: new mongoose.Types.ObjectId(memberId),
  })
    .sort({ startDate: -1, createdAt: -1 })
    .populate('trainerId', 'name email mobile');

  return plans;
}

/**
 * Update an existing workout plan.
 */
export async function updateWorkoutPlan(
  planId: string,
  data: UpdateWorkoutPlanInput,
  actor: WorkoutActor,
) {
  const plan = await getAuthorizedWorkoutPlan(planId, actor);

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

  if (data.days !== undefined) {
    plan.days = data.days;
  }

  await plan.save();

  return plan;
}


export interface UpdateExerciseProgressInput {
  dayOfWeek: number;
  exerciseId: string;
  sessionDate: string; // YYYY-MM-DD
  isCompleted: boolean;
}

/**
 * Get the logged-in member's exercise progress for a particular date.
 */
export async function getMyWorkoutProgress(
  actor: WorkoutActor,
  sessionDate: string,
) {
  if (actor.role !== UserRole.MEMBER) {
    return fail('Only members can access workout progress', 403);
  }

  if (!/^\d{4}-\d{2}-\d{2}$/.test(sessionDate)) {
    return fail('Invalid session date. Use YYYY-MM-DD format', 400);
  }

  const member = await Member.findOne({ userId: actor.userId });

  if (!member) {
    return fail('Member profile not found', 404);
  }

  const plan = await WorkoutPlan.findOne({
    memberId: member._id,
    status: WorkoutPlanStatus.ACTIVE,
  }).sort({ startDate: -1, createdAt: -1 });

  if (!plan) {
    return fail('No active workout plan found', 404);
  }

  const progress = await WorkoutProgress.findOne({
    memberId: member._id,
    workoutPlanId: plan._id,
  }).lean();

  const exerciseProgress = (progress?.exerciseProgress ?? []).filter(
    (item) => item.sessionDate === sessionDate,
  );

  return {
    workoutPlanId: plan._id,
    sessionDate,
    exerciseProgress,
  };
}

/**
 * Save or update one exercise's completion status in MongoDB.
 */
export async function updateMyExerciseProgress(
  actor: WorkoutActor,
  data: UpdateExerciseProgressInput,
) {
  if (actor.role !== UserRole.MEMBER) {
    return fail('Only members can update workout progress', 403);
  }

  if (
    !Number.isInteger(data.dayOfWeek) ||
    data.dayOfWeek < 1 ||
    data.dayOfWeek > 7
  ) {
    return fail('Invalid workout day', 400);
  }

  validateObjectId(data.exerciseId, 'exercise ID');

  if (!/^\d{4}-\d{2}-\d{2}$/.test(data.sessionDate)) {
    return fail('Invalid session date. Use YYYY-MM-DD format', 400);
  }

  if (typeof data.isCompleted !== 'boolean') {
    return fail('isCompleted must be true or false', 400);
  }

  const member = await Member.findOne({ userId: actor.userId });

  if (!member) {
    return fail('Member profile not found', 404);
  }

  const plan = await WorkoutPlan.findOne({
    memberId: member._id,
    status: WorkoutPlanStatus.ACTIVE,
  }).sort({ startDate: -1, createdAt: -1 });

  if (!plan) {
    return fail('No active workout plan found', 404);
  }

  const workoutDay = plan.days.find(
    (day) => day.dayOfWeek === data.dayOfWeek,
  );

  if (!workoutDay) {
    return fail('Workout day not found in assigned plan', 404);
  }

  const exerciseExists = workoutDay.exercises.some(
    (exercise) => String(exercise._id) === data.exerciseId,
  );

  if (!exerciseExists) {
    return fail('Exercise does not belong to this workout day', 404);
  }

  let progress = await WorkoutProgress.findOne({
    memberId: member._id,
    workoutPlanId: plan._id,
  });

  if (!progress) {
    progress = new WorkoutProgress({
      memberId: member._id,
      workoutPlanId: plan._id,
      exerciseProgress: [],
    });
  }

  const existingEntry = progress.exerciseProgress.find(
    (item) =>
      item.dayOfWeek === data.dayOfWeek &&
      String(item.exerciseId) === data.exerciseId &&
      item.sessionDate === data.sessionDate,
  );

  if (existingEntry) {
    existingEntry.isCompleted = data.isCompleted;
    existingEntry.completedAt = data.isCompleted ? new Date() : null;
  } else {
    progress.exerciseProgress.push({
      dayOfWeek: data.dayOfWeek,
      exerciseId: new mongoose.Types.ObjectId(data.exerciseId),
      sessionDate: data.sessionDate,
      isCompleted: data.isCompleted,
      completedAt: data.isCompleted ? new Date() : null,
    });
  }

  await progress.save();

  return {
    workoutPlanId: plan._id,
    sessionDate: data.sessionDate,
    exerciseProgress: progress.exerciseProgress.filter(
      (item) => item.sessionDate === data.sessionDate,
    ),
  };
}

