
import mongoose from 'mongoose';

import {
  WorkoutTemplate,
  IWorkoutTemplateDay,
} from '../models/WorkoutTemplate.model';

import { Branch } from '../models/Branch.model';
import { UserRole } from '../constants/roles.enum';

export interface WorkoutTemplateActor {
  userId: string;
  role: UserRole;
  branchId?: string;
}

export interface CreateWorkoutTemplateInput {
  name: string;
  description?: string;
  days: IWorkoutTemplateDay[];
}

export interface UpdateWorkoutTemplateInput {
  name?: string;
  description?: string;
  days?: IWorkoutTemplateDay[];
}

export interface WorkoutTemplateFilters {
  search?: string;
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
 * Build template visibility filter.
 *
 * SUPER_ADMIN:
 * All branches (read-only).
 *
 * BRANCH_ADMIN:
 * All templates in own branch.
 *
 * TRAINER:
 * Branch Admin templates + own Trainer templates
 * from the same branch.
 */
function getVisibilityFilter(actor: WorkoutTemplateActor) {
  if (actor.role === UserRole.SUPER_ADMIN) {
    return {};
  }

  if (actor.role === UserRole.BRANCH_ADMIN) {
    const branchId = requireBranchId(actor.branchId);

    return { branchId };
  }

  if (actor.role === UserRole.TRAINER) {
    const branchId = requireBranchId(actor.branchId);

    validateObjectId(actor.userId, 'authenticated user ID');

    return {
      branchId,
      $or: [
        {
          createdByRole: UserRole.BRANCH_ADMIN,
        },
        {
          createdBy: actor.userId,
          createdByRole: UserRole.TRAINER,
        },
      ],
    };
  }

  return fail(
    'You are not allowed to access Workout Templates',
    403,
  );
}

/**
 * Verify permission to manage a template.
 *
 * Trainer:
 * Can manage only their own templates.
 *
 * Branch Admin:
 * Can manage only templates created by themselves.
 *
 * Super Admin:
 * Read-only.
 */
async function getAuthorizedTemplate(
  templateId: string,
  actor: WorkoutTemplateActor,
) {
  validateObjectId(templateId, 'workout template ID');
  validateObjectId(actor.userId, 'authenticated user ID');

  if (
    actor.role !== UserRole.TRAINER &&
    actor.role !== UserRole.BRANCH_ADMIN
  ) {
    return fail(
      'You are not allowed to manage workout templates',
      403,
    );
  }

  const branchId = requireBranchId(actor.branchId);

  const template = await WorkoutTemplate.findOne({
    _id: templateId,
    branchId,
    createdBy: actor.userId,
    createdByRole: actor.role,
    isActive: true,
  });

  if (!template) {
    return fail(
      'Workout template not found or you do not have permission to manage it',
      404,
    );
  }

  return template;
}

/**
 * Get visible workout templates.
 */
export async function getWorkoutTemplates(
  actor: WorkoutTemplateActor,
  filters: WorkoutTemplateFilters = {},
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

  const page = Math.max(
    1,
    Math.floor(Number(filters.page) || 1),
  );

  const limit = Math.min(
    100,
    Math.max(1, Math.floor(Number(filters.limit) || 20)),
  );

  const skip = (page - 1) * limit;

  const [templates, total] = await Promise.all([
    WorkoutTemplate.find(query)
      .populate('createdBy', 'name email role')
      .populate('branchId', 'name')
      .sort({ updatedAt: -1 })
      .skip(skip)
      .limit(limit)
      .lean(),

    WorkoutTemplate.countDocuments(query),
  ]);

  return {
    templates,
    pagination: {
      total,
      page,
      limit,
      totalPages: Math.ceil(total / limit),
    },
  };
}

/**
 * Get one visible workout template.
 */
export async function getWorkoutTemplateById(
  templateId: string,
  actor: WorkoutTemplateActor,
) {
  validateObjectId(templateId, 'workout template ID');

  const template = await WorkoutTemplate.findOne({
    _id: templateId,
    ...getVisibilityFilter(actor),
    isActive: true,
  })
    .populate('createdBy', 'name email role')
    .populate('branchId', 'name');

  if (!template) {
    return fail('Workout template not found', 404);
  }

  return template;
}

/**
 * Create a workout template.
 *
 * Branch Admin:
 * Creates branch-wide templates visible to all trainers
 * in the same branch.
 *
 * Trainer:
 * Creates personal templates visible only to themselves
 * and their Branch Admin.
 */
export async function createWorkoutTemplate(
  data: CreateWorkoutTemplateInput,
  actor: WorkoutTemplateActor,
) {
  if (
    actor.role !== UserRole.TRAINER &&
    actor.role !== UserRole.BRANCH_ADMIN
  ) {
    return fail(
      'Only Trainers and Branch Admins can create workout templates',
      403,
    );
  }

  validateObjectId(actor.userId, 'authenticated user ID');

  const branchId = requireBranchId(actor.branchId);

  await verifyActiveBranch(branchId);

  const template = await WorkoutTemplate.create({
    name: data.name.trim(),
    description: data.description?.trim(),
    days: data.days,
    createdBy: actor.userId,
    createdByRole: actor.role,
    branchId,
    isActive: true,
  });

  return template;
}

/**
 * Update an existing owned workout template.
 */
export async function updateWorkoutTemplate(
  templateId: string,
  data: UpdateWorkoutTemplateInput,
  actor: WorkoutTemplateActor,
) {
  const template = await getAuthorizedTemplate(
    templateId,
    actor,
  );

  if (data.name !== undefined) {
    template.name = data.name.trim();
  }

  if (data.description !== undefined) {
    template.description = data.description.trim();
  }

  if (data.days !== undefined) {
    template.days = data.days;
  }

  await template.save();

  return template;
}

/**
 * Soft-delete / deactivate an owned workout template.
 */
export async function deactivateWorkoutTemplate(
  templateId: string,
  actor: WorkoutTemplateActor,
) {
  const template = await getAuthorizedTemplate(
    templateId,
    actor,
  );

  template.isActive = false;

  await template.save();

  return template;
}
