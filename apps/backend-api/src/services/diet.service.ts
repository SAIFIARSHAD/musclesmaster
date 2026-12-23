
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
  // Backward compatibility for existing single-member clients.
  memberId?: string;
  memberIds?: string[];

  name: string;
  description?: string;
  startDate: string | Date;
  endDate?: string | Date;
  targetNutrition?: IDietNutrition;
  days: CreateDietDayInput[];
}

export interface UpdateDietPlanInput {
  // When provided, this is the final list of members
  // who should remain assigned to this plan group.
  memberIds?: string[];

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
    return fail(
      'Diet plans can only be assigned to active members',
      400,
    );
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
      return fail(
        'You cannot access members from another branch',
        403,
      );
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
      return fail(
        'You cannot access this branch diet plan',
        403,
      );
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

function getRequestedMemberIds(
  data: CreateDietPlanInput,
): string[] {
  const ids = data.memberIds?.length
    ? data.memberIds
    : data.memberId
      ? [data.memberId]
      : [];

  if (ids.length === 0) {
    return fail('At least one member ID is required', 400);
  }

  const uniqueIds = [...new Set(ids.map((id) => String(id)))];

  if (uniqueIds.length !== ids.length) {
    return fail('Duplicate member IDs are not allowed', 400);
  }

  return uniqueIds;
}

function getPlanPayload(data: {
  name: string;
  description?: string;
  startDate: Date;
  endDate?: Date;
  targetNutrition?: IDietNutrition;
  days: CreateDietDayInput[];
}) {
  return {
    name: data.name.trim(),
    description: data.description?.trim(),
    startDate: data.startDate,
    endDate: data.endDate,
    targetNutrition: data.targetNutrition ?? emptyNutrition(),
    days: prepareDietDays(data.days),
  };
}

/**
 * Create one plan document per member.
 * All created documents share one assignmentGroupId.
 */
export async function createDietPlan(
  data: CreateDietPlanInput,
  actor: DietActor,
) {
  const memberIds = getRequestedMemberIds(data);

  const members: Array<
  Awaited<ReturnType<typeof getAuthorizedMember>>
> = [];

  for (const memberId of memberIds) {
    const member = await getAuthorizedMember(memberId, actor);
    members.push(member);
  }

  const startDate = new Date(data.startDate);
  const endDate = data.endDate
    ? new Date(data.endDate)
    : undefined;

  validateDateRange(startDate, endDate);

  const groupId = new mongoose.Types.ObjectId().toString();

  const payload = getPlanPayload({
    ...data,
    startDate,
    endDate,
  });

  const session = await mongoose.startSession();

  try {
    const createdPlans: unknown[] = [];

    await session.withTransaction(async () => {
      for (const member of members) {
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
          assignmentGroupId: groupId,
          ...payload,
          status: DietPlanStatus.ACTIVE,
        });

        await plan.save({ session });

        createdPlans.push(plan.toObject());
      }
    });

    return {
      assignmentGroupId: groupId,
      assignedCount: createdPlans.length,
      plans: createdPlans,
    };
  } finally {
    await session.endSession();
  }
}

/**
 * Get the logged-in member's active diet plan.
 */
export async function getMyDietPlan(actor: DietActor) {
  if (actor.role !== UserRole.MEMBER) {
    return fail(
      'Only members can access this endpoint',
      403,
    );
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

  return DietPlan.find({
    memberId: new mongoose.Types.ObjectId(memberId),
  })
    .sort({ startDate: -1, createdAt: -1 })
    .populate(
      'memberId',
      'firstName lastName memberId email mobile',
    )
    .populate('trainerId', 'name email mobile');
}

/**
 * Get a particular diet plan by ID,
 * including all active members assigned to its group.
 */
export async function getDietPlanById(
  planId: string,
  actor: DietActor,
) {
  const plan = await getAuthorizedDietPlan(planId, actor);

  await plan.populate(
    'memberId',
    'firstName lastName memberId email mobile',
  );

  await plan.populate('trainerId', 'name email mobile');

  // Fetch all active assignments belonging to this group.
  const assignedPlans = plan.assignmentGroupId
    ? await DietPlan.find({
        assignmentGroupId: plan.assignmentGroupId,
        status: DietPlanStatus.ACTIVE,
      }).populate(
        'memberId',
        'firstName lastName memberId email mobile',
      )
    : [plan];

  const assignedMembers = assignedPlans
    .map((assignedPlan) => assignedPlan.memberId)
    .filter((member) => member != null);

  return {
    ...plan.toObject(),
    assignedMembers,
  };
}

/**
 * Update diet content for every active plan in a group.
 *
 * If memberIds is supplied, it represents the final desired
 * membership of the group. Members omitted from the list are
 * deactivated; new members receive a new plan document.
 */
export async function updateDietPlan(
  planId: string,
  data: UpdateDietPlanInput,
  actor: DietActor,
) {
  const selectedPlan = await getAuthorizedDietPlan(
    planId,
    actor,
  );

  if (selectedPlan.status === DietPlanStatus.COMPLETED) {
    return fail(
      'Completed diet plans cannot be updated',
      400,
    );
  }

  const groupId =
    selectedPlan.assignmentGroupId ||
    new mongoose.Types.ObjectId().toString();

  const groupPlans = selectedPlan.assignmentGroupId
    ? await DietPlan.find({
        assignmentGroupId: selectedPlan.assignmentGroupId,
      })
    : [selectedPlan];

  // Verify access to every plan in the group.
  for (const groupPlan of groupPlans) {
    await getAuthorizedDietPlan(
      String(groupPlan._id),
      actor,
    );
  }

  const currentActivePlans = groupPlans.filter(
    (plan) => plan.status === DietPlanStatus.ACTIVE,
  );

  if (currentActivePlans.length === 0) {
    return fail(
      'This diet plan group has no active assignments',
      400,
    );
  }

  const startDate =
    data.startDate !== undefined
      ? new Date(data.startDate)
      : selectedPlan.startDate;

  const endDate =
    data.endDate !== undefined
      ? new Date(data.endDate)
      : selectedPlan.endDate;

  validateDateRange(startDate, endDate);

  const desiredMemberIds = data.memberIds !== undefined
    ? [...new Set(data.memberIds.map(String))]
    : currentActivePlans.map(
        (plan) => String(plan.memberId),
      );

  if (desiredMemberIds.length === 0) {
    return fail(
      'A diet plan must have at least one assigned member',
      400,
    );
  }

  if (desiredMemberIds.length !== (data.memberIds ?? desiredMemberIds).length) {
    return fail(
      'Duplicate member IDs are not allowed',
      400,
    );
  }

  const desiredMembers: Array<
  Awaited<ReturnType<typeof getAuthorizedMember>>
> = [];

  for (const memberId of desiredMemberIds) {
    desiredMembers.push(
      await getAuthorizedMember(memberId, actor),
    );
  }

  const payload = {
    name: data.name?.trim() ?? selectedPlan.name,
    description:
      data.description !== undefined
        ? data.description.trim()
        : selectedPlan.description,
    startDate,
    endDate,
    targetNutrition:
      data.targetNutrition ?? selectedPlan.targetNutrition,
    days:
      data.days !== undefined
        ? prepareDietDays(data.days)
        : selectedPlan.days,
  };

  const session = await mongoose.startSession();

  try {
    let updatedCount = 0;
    let addedCount = 0;
    let removedCount = 0;

    await session.withTransaction(async () => {
      // Attach a group ID to older single-member plans.
      if (!selectedPlan.assignmentGroupId) {
        selectedPlan.assignmentGroupId = groupId;
        await selectedPlan.save({ session });
      }

      const desiredSet = new Set(desiredMemberIds);

      // Deactivate assignments which were removed.
      for (const existingPlan of groupPlans) {
        const existingMemberId = String(existingPlan.memberId);

        if (
          existingPlan.status === DietPlanStatus.ACTIVE &&
          !desiredSet.has(existingMemberId)
        ) {
          existingPlan.status = DietPlanStatus.INACTIVE;
          await existingPlan.save({ session });
          removedCount++;
        }
      }

      const existingByMember = new Map(
        groupPlans.map((plan) => [
          String(plan.memberId),
          plan,
        ]),
      );

      // Update existing assignments or create new ones.
      for (const member of desiredMembers) {
        const memberId = String(member._id);
        const existingPlan = existingByMember.get(memberId);

        if (existingPlan) {
          if (
            existingPlan.status === DietPlanStatus.COMPLETED
          ) {
            return fail(
              'A completed member diet plan cannot be reactivated',
              400,
            );
          }

          const wasInactive =
            existingPlan.status !== DietPlanStatus.ACTIVE;

          if (wasInactive) {
            await DietPlan.updateMany(
              {
                memberId: member._id,
                status: DietPlanStatus.ACTIVE,
                _id: { $ne: existingPlan._id },
              },
              {
                $set: {
                  status: DietPlanStatus.INACTIVE,
                },
              },
              { session },
            );

            addedCount++;
          }

          existingPlan.name = payload.name;
          existingPlan.description = payload.description;
          existingPlan.startDate = payload.startDate;
          existingPlan.endDate = payload.endDate;
          existingPlan.set(
            'targetNutrition',
            payload.targetNutrition,
          );
          existingPlan.set('days', payload.days);
          existingPlan.status = DietPlanStatus.ACTIVE;
          existingPlan.assignmentGroupId = groupId;

          await existingPlan.save({ session });
          updatedCount++;
        } else {
          // Deactivate any previous active plan for this member.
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

          const newPlan = new DietPlan({
            memberId: member._id,
            trainerId: member.trainerId,
            branchId: member.branchId,
            assignmentGroupId: groupId,
            ...payload,
            status: DietPlanStatus.ACTIVE,
          });

          await newPlan.save({ session });
          addedCount++;
        }
      }
    });

    const updatedPlans = await DietPlan.find({
      assignmentGroupId: groupId,
      status: DietPlanStatus.ACTIVE,
    })
      .populate(
        'memberId',
        'firstName lastName memberId email mobile',
      )
      .populate('trainerId', 'name email mobile');

    return {
      assignmentGroupId: groupId,
      updatedCount,
      addedCount,
      removedCount,
      assignedCount: updatedPlans.length,
      plans: updatedPlans,
    };
  } finally {
    await session.endSession();
  }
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
    return fail(
      'Completed diet plans cannot be deactivated',
      400,
    );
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
    return fail(
      'Only trainers can access this endpoint',
      403,
    );
  }

  const branchId = requireBranchId(actor.branchId);

  return DietPlan.find({
    trainerId: actor.userId,
    branchId,
  })
    .sort({ createdAt: -1 })
    .populate(
      'memberId',
      'firstName lastName memberId email mobile',
    )
    .populate('trainerId', 'name email mobile');
}
