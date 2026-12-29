import mongoose from 'mongoose';

import { Member, MemberStatus } from '../models/Member.model';
import { MemberProfile } from '../models/MemberProfile.model';
import { FitnessProgress } from '../models/FitnessProgress.model';
import { UserRole } from '../constants/roles.enum';

export interface FitnessProgressActor {
  userId: string;
  role: UserRole;
  branchId?: string;
}

export interface CreateFitnessProgressInput {
  height?: number;
  weight: number;
  bodyFatPercentage?: number;

  measurements?: {
    chest?: number;
    waist?: number;
    hips?: number;
    arms?: number;
    thighs?: number;
  };

  fitnessGoal?: string;
  targetWeight?: number;
  notes?: string;
  recordedAt?: string | Date;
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

/**
 * Verify whether an actor can manage a member's fitness progress.
 */
async function getAuthorizedMember(
  memberId: string,
  actor: FitnessProgressActor,
) {
  validateObjectId(memberId, 'member ID');

  const member = await Member.findById(memberId);

  if (!member) {
    return fail('Member not found', 404);
  }

  if (member.status !== MemberStatus.ACTIVE) {
    return fail('Fitness progress can only be recorded for active members', 400);
  }

  if (actor.role === UserRole.SUPER_ADMIN) {
    // Super Admin can manage members across branches.
  } else if (actor.role === UserRole.BRANCH_ADMIN) {
    const branchId = requireBranchId(actor.branchId);

    if (String(member.branchId) !== branchId) {
      return fail('You cannot access members from another branch', 403);
    }
  } else if (actor.role === UserRole.TRAINER) {
    const branchId = requireBranchId(actor.branchId);

    if (String(member.branchId) !== branchId) {
      return fail('You cannot access members from another branch', 403);
    }

    if (String(member.trainerId) !== actor.userId) {
      return fail('You can manage only your assigned members', 403);
    }
  } else {
    return fail('Access denied', 403);
  }

  if (!member.trainerId) {
    return fail('No trainer is assigned to this member', 400);
  }

  return member;
}

/**
 * Create a historical fitness progress record.
 * Also synchronize the latest fitness details with MemberProfile.
 */
export async function createFitnessProgress(
  memberId: string,
  data: CreateFitnessProgressInput,
  actor: FitnessProgressActor,
) {
  const member = await getAuthorizedMember(memberId, actor);

  if (!Number.isFinite(data.weight) || data.weight <= 0) {
    return fail('A valid weight is required', 400);
  }

  const optionalMeasurements = [
    data.height,
    data.bodyFatPercentage,
    data.targetWeight,
    data.measurements?.chest,
    data.measurements?.waist,
    data.measurements?.hips,
    data.measurements?.arms,
    data.measurements?.thighs,
  ];

  if (
    optionalMeasurements.some(
      (value) => value !== undefined &&
        (!Number.isFinite(value) || value < 0),
    )
  ) {
    return fail('Fitness measurements must be valid non-negative numbers', 400);
  }

  if (
    data.height !== undefined &&
    data.height <= 0
  ) {
    return fail('Height must be greater than zero', 400);
  }

  if (
    data.targetWeight !== undefined &&
    data.targetWeight <= 0
  ) {
    return fail('Target weight must be greater than zero', 400);
  }

  if (
    data.bodyFatPercentage !== undefined &&
    data.bodyFatPercentage > 100
  ) {
    return fail('Body fat percentage cannot exceed 100', 400);
  }

  const recordedAt = data.recordedAt
    ? new Date(data.recordedAt)
    : new Date();

  if (Number.isNaN(recordedAt.getTime())) {
    return fail('Invalid recorded date', 400);
  }
  if (recordedAt.getTime() > Date.now()) {
  return fail('Recorded date cannot be in the future', 400);
}

  const session = await mongoose.startSession();

  try {
    let createdProgress: unknown = null;

    await session.withTransaction(async () => {
      const progress = new FitnessProgress({
        memberId: member._id,
        trainerId: member.trainerId,
        height: data.height,
        weight: data.weight,
        bodyFatPercentage: data.bodyFatPercentage,
        measurements: data.measurements,
        fitnessGoal: data.fitnessGoal?.trim(),
        targetWeight: data.targetWeight,
        notes: data.notes?.trim(),
        recordedAt,
      });

      await progress.save({ session });

// Get the latest fitness progress record.
const latestProgress = await FitnessProgress.findOne({
  memberId: member._id,
})
  .sort({ recordedAt: -1, createdAt: -1 })
  .session(session);

if (!latestProgress) {
  throw new Error('Latest fitness progress could not be found');
}

// Synchronize MemberProfile from the latest trainer record only.
const profile = await MemberProfile.findOne({
  memberId: member._id,
}).session(session);

const memberProfile =
  profile ?? new MemberProfile({ memberId: member._id });

memberProfile.weight = latestProgress.weight;
memberProfile.height = latestProgress.height;
memberProfile.fitnessGoal = latestProgress.fitnessGoal;

if (latestProgress.height && latestProgress.weight) {
  const heightInMetres = latestProgress.height / 100;

  memberProfile.bmi = Number(
    (
      latestProgress.weight /
      (heightInMetres * heightInMetres)
    ).toFixed(2),
  );
} else {
  memberProfile.bmi = undefined;
}

await memberProfile.save({ session });

      createdProgress = progress.toObject();
    });

    if (!createdProgress) {
      throw new Error('Fitness progress could not be saved');
    }

    return createdProgress;
  } finally {
    await session.endSession();
  }
}

/**
 * Get fitness progress history for a member.
 * Only Super Admin, Branch Admin and assigned Trainer can access it.
 */
export async function getMemberFitnessProgress(
  memberId: string,
  actor: FitnessProgressActor,
) {
  const member = await getAuthorizedMember(memberId, actor);

  return FitnessProgress.find({
    memberId: member._id,
  })
    .sort({ recordedAt: -1, createdAt: -1 })
    .populate('trainerId', 'name email')
    .lean();
}

/**
 * Get fitness progress history for the logged-in member.
 */
export async function getMyFitnessProgress(
  actor: FitnessProgressActor,
) {
  if (actor.role !== UserRole.MEMBER) {
    return fail('Only members can access their own fitness progress', 403);
  }

  const member = await Member.findOne({
    userId: actor.userId,
  });

  if (!member) {
    return fail('Member profile not found', 404);
  }

  return FitnessProgress.find({
    memberId: member._id,
  })
    .sort({ recordedAt: -1, createdAt: -1 })
    .populate('trainerId', 'name email')
    .lean();
}
