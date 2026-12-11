
import mongoose from 'mongoose';

import {
  Exercise,
  ExerciseScope,
} from '../models/Exercise.model';

import { Branch } from '../models/Branch.model';
import { UserRole } from '../constants/roles.enum';

export interface ExerciseActor {
  userId: string;
  role: UserRole;
  branchId?: string;
}

export interface CreateExerciseInput {
  name: string;
  description?: string;
  category: string;
  muscleGroup: string[];
  equipment?: string[];
  instructions?: string;
  imageUrl?: string;
}

export interface UpdateExerciseInput {
  name?: string;
  description?: string;
  category?: string;
  muscleGroup?: string[];
  equipment?: string[];
  instructions?: string;
  imageUrl?: string | null;
}

export interface ExerciseFilters {
  search?: string;
  category?: string;
  muscleGroup?: string;
  equipment?: string;
  page?: number;
  limit?: number;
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

function escapeRegex(value: string): string {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

async function verifyActiveBranch(branchId: string) {
  const branch = await Branch.findOne({
    _id: branchId,
    isActive: true,
  }).select('_id');

  if (!branch) {
    return fail('Branch not found or inactive', 400);
  }

  return branch;
}

/**
 * Build visibility filter.
 *
 * SUPER_ADMIN: Common and all branch exercises.
 * BRANCH_ADMIN / TRAINER: Common and own branch exercises.
 */
function getVisibilityFilter(actor: ExerciseActor) {
  if (actor.role === UserRole.SUPER_ADMIN) {
    return {};
  }

  if (
    actor.role === UserRole.BRANCH_ADMIN ||
    actor.role === UserRole.TRAINER
  ) {
    const branchId = requireBranchId(actor.branchId);

    return {
      $or: [
        { scope: ExerciseScope.COMMON },
        {
          scope: ExerciseScope.BRANCH,
          branchId,
        },
      ],
    };
  }

  return fail('You are not allowed to access Exercise Library', 403);
}

/**
 * Verify permission to manage an existing exercise.
 */
async function getAuthorizedExercise(
  exerciseId: string,
  actor: ExerciseActor,
) {
  validateObjectId(exerciseId, 'exercise ID');

  const exercise = await Exercise.findById(exerciseId);

  if (!exercise) {
    return fail('Exercise not found', 404);
  }

  if (exercise.scope === ExerciseScope.COMMON) {
    if (actor.role !== UserRole.SUPER_ADMIN) {
      return fail(
        'Only Super Admin can manage common exercises',
        403,
      );
    }

    return exercise;
  }

  if (exercise.scope !== ExerciseScope.BRANCH) {
    return fail('Invalid exercise scope', 400);
  }

  const branchId = requireBranchId(actor.branchId);

  if (String(exercise.branchId) !== branchId) {
    return fail(
      'You cannot manage exercises from another branch',
      403,
    );
  }

  if (actor.role === UserRole.BRANCH_ADMIN) {
    return exercise;
  }

  if (actor.role === UserRole.TRAINER) {
    if (String(exercise.createdBy) !== actor.userId) {
      return fail(
        'You can manage only exercises created by you',
        403,
      );
    }

    return exercise;
  }

  return fail('You are not allowed to manage this exercise', 403);
}

/**
 * Get Exercise Library with search and filters.
 */
export async function getExercises(
  actor: ExerciseActor,
  filters: ExerciseFilters = {},
) {
  const visibilityFilter = getVisibilityFilter(actor);

  const query: Record<string, any> = {
    ...visibilityFilter,
    isActive: true,
  };

  if (filters.search?.trim()) {
    const searchRegex = new RegExp(
      escapeRegex(filters.search.trim()),
      'i',
    );

    query.$and = [
      {
        $or: [
          { name: searchRegex },
          { description: searchRegex },
        ],
      },
    ];
  }

  if (filters.category?.trim()) {
    query.category = new RegExp(
      `^${escapeRegex(filters.category.trim())}$`,
      'i',
    );
  }

  if (filters.muscleGroup?.trim()) {
    query.muscleGroup = new RegExp(
      `^${escapeRegex(filters.muscleGroup.trim())}$`,
      'i',
    );
  }

  if (filters.equipment?.trim()) {
    query.equipment = new RegExp(
      `^${escapeRegex(filters.equipment.trim())}$`,
      'i',
    );
  }

  const page = Math.max(
    1,
    Math.floor(Number(filters.page) || 1),
  );

  const limit = Math.min(
    100,
    Math.max(1, Math.floor(Number(filters.limit) || 20)),
  );

  const skip = (page - 1) * limit;

  const [exercises, total] = await Promise.all([
    Exercise.find(query)
      .populate('createdBy', 'name email role')
      .sort({ name: 1 })
      .skip(skip)
      .limit(limit)
      .lean(),

    Exercise.countDocuments(query),
  ]);

  return {
    exercises,
    pagination: {
      total,
      page,
      limit,
      totalPages: Math.ceil(total / limit),
    },
  };
}

/**
 * Get one exercise visible to the current actor.
 */
export async function getExerciseById(
  exerciseId: string,
  actor: ExerciseActor,
) {
  validateObjectId(exerciseId, 'exercise ID');

  const exercise = await Exercise.findOne({
    _id: exerciseId,
    ...getVisibilityFilter(actor),
  }).populate('createdBy', 'name email role');

  if (!exercise) {
    return fail('Exercise not found', 404);
  }

  return exercise;
}

/**
 * Create an exercise.
 *
 * Super Admin: Common exercise.
 * Branch Admin / Trainer: Own branch exercise.
 */
export async function createExercise(
  data: CreateExerciseInput,
  actor: ExerciseActor,
) {
  if (
    actor.role !== UserRole.SUPER_ADMIN &&
    actor.role !== UserRole.BRANCH_ADMIN &&
    actor.role !== UserRole.TRAINER
  ) {
    return fail('You are not allowed to create exercises', 403);
  }

  validateObjectId(actor.userId, 'authenticated user ID');

  let scope: ExerciseScope;
  let branchId: string | null = null;

  if (actor.role === UserRole.SUPER_ADMIN) {
    scope = ExerciseScope.COMMON;
  } else {
    scope = ExerciseScope.BRANCH;
    branchId = requireBranchId(actor.branchId);
    await verifyActiveBranch(branchId);
  }

  const exercise = await Exercise.create({
    name: data.name.trim(),
    description: data.description?.trim(),
    category: data.category.trim(),
    muscleGroup: data.muscleGroup.map((item) => item.trim()),
    equipment: (data.equipment ?? []).map((item) => item.trim()),
    instructions: data.instructions?.trim(),
    imageUrl: data.imageUrl?.trim(),
    scope,
    branchId,
    createdBy: actor.userId,
    isActive: true,
  });

  return exercise;
}

/**
 * Update an existing authorized exercise.
 */
export async function updateExercise(
  exerciseId: string,
  data: UpdateExerciseInput,
  actor: ExerciseActor,
) {
  const exercise = await getAuthorizedExercise(
    exerciseId,
    actor,
  );

  if (data.name !== undefined) {
    exercise.name = data.name.trim();
  }

  if (data.description !== undefined) {
    exercise.description = data.description.trim();
  }

  if (data.category !== undefined) {
    exercise.category = data.category.trim();
  }

  if (data.muscleGroup !== undefined) {
    exercise.muscleGroup = data.muscleGroup.map(
      (item) => item.trim(),
    );
  }

  if (data.equipment !== undefined) {
    exercise.equipment = data.equipment.map(
      (item) => item.trim(),
    );
  }

  if (data.instructions !== undefined) {
    exercise.instructions = data.instructions.trim();
  }

  if (data.imageUrl !== undefined) {
    exercise.imageUrl = data.imageUrl?.trim();
  }

  await exercise.save();

  return exercise;
}

/**
 * Activate or deactivate an authorized exercise.
 */
export async function updateExerciseStatus(
  exerciseId: string,
  isActive: boolean,
  actor: ExerciseActor,
) {
  const exercise = await getAuthorizedExercise(
    exerciseId,
    actor,
  );

  exercise.isActive = isActive;

  await exercise.save();

  return exercise;
}
