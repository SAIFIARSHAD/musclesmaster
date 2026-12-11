
import { Router } from 'express';

import {
  createWorkoutPlanHandler,
  getMyWorkoutPlanHandler,
  getMemberWorkoutPlansHandler,
  updateWorkoutPlanHandler,
  getMyWorkoutProgressHandler,
  updateMyExerciseProgressHandler,
} from '../controllers/workout.controller';

import {
  getExercisesHandler,
  getExerciseByIdHandler,
  createExerciseHandler,
  updateExerciseHandler,
  updateExerciseStatusHandler,
} from '../controllers/exercise.controller';

import {
  getWorkoutTemplatesHandler,
  getWorkoutTemplateByIdHandler,
  createWorkoutTemplateHandler,
  updateWorkoutTemplateHandler,
  deactivateWorkoutTemplateHandler,
} from '../controllers/workoutTemplate.controller';

import { authenticate } from '../middlewares/auth.middleware';
import { allowRoles } from '../middlewares/role.middleware';
import { UserRole } from '../constants/roles.enum';

import {
  validateCreateWorkoutPlan,
  validateUpdateWorkoutPlan,
} from '../validators/workout.validator';

import {
  validateCreateExercise,
  validateUpdateExercise,
  validateExerciseStatus,
} from '../validators/exercise.validator';

import {
  validateCreateWorkoutTemplate,
  validateUpdateWorkoutTemplate,
} from '../validators/workoutTemplate.validator';

const router = Router();

// All workout and exercise APIs require authentication.
router.use(authenticate);

// ==========================================
// ROLE CONFIGURATIONS
// ==========================================

const exerciseAccessRoles = [
  UserRole.SUPER_ADMIN,
  UserRole.BRANCH_ADMIN,
  UserRole.TRAINER,
];

const workoutTemplateReadRoles = [
  UserRole.SUPER_ADMIN,
  UserRole.BRANCH_ADMIN,
  UserRole.TRAINER,
];

const workoutTemplateManageRoles = [
  UserRole.BRANCH_ADMIN,
  UserRole.TRAINER,
];

// ==========================================
// EXERCISE LIBRARY ROUTES
// ==========================================

// Get exercises with optional search and filters.
router.get(
  '/exercises',
  allowRoles(...exerciseAccessRoles),
  getExercisesHandler,
);

// Get exercise details.
router.get(
  '/exercises/:id',
  allowRoles(...exerciseAccessRoles),
  getExerciseByIdHandler,
);

// Create common or branch-specific exercise.
router.post(
  '/exercises',
  allowRoles(...exerciseAccessRoles),
  validateCreateExercise,
  createExerciseHandler,
);

// Update an exercise.
router.put(
  '/exercises/:id',
  allowRoles(...exerciseAccessRoles),
  validateUpdateExercise,
  updateExerciseHandler,
);

// Activate or deactivate an exercise.
router.patch(
  '/exercises/:id/status',
  allowRoles(...exerciseAccessRoles),
  validateExerciseStatus,
  updateExerciseStatusHandler,
);

// ==========================================
// WORKOUT TEMPLATE ROUTES
// ==========================================

// Trainer:
// - Own templates.
// - Branch Admin-created templates in own branch.
//
// Branch Admin:
// - All templates in own branch.
//
// Super Admin:
// - All templates across branches.
//
// All three roles have read access.

router.get(
  '/templates',
  allowRoles(...workoutTemplateReadRoles),
  getWorkoutTemplatesHandler,
);

router.get(
  '/templates/:id',
  allowRoles(...workoutTemplateReadRoles),
  getWorkoutTemplateByIdHandler,
);

// Trainer and Branch Admin can create templates.
// Creator identity and branch are assigned by backend.
router.post(
  '/templates',
  allowRoles(...workoutTemplateManageRoles),
  validateCreateWorkoutTemplate,
  createWorkoutTemplateHandler,
);

// Trainer and Branch Admin can update.
// Service verifies that the template belongs to the creator.
router.put(
  '/templates/:id',
  allowRoles(...workoutTemplateManageRoles),
  validateUpdateWorkoutTemplate,
  updateWorkoutTemplateHandler,
);

// Trainer and Branch Admin can deactivate their own templates.
// Service verifies ownership before deactivation.
router.delete(
  '/templates/:id',
  allowRoles(...workoutTemplateManageRoles),
  deactivateWorkoutTemplateHandler,
);

// ==========================================
// MEMBER WORKOUT ROUTES
// ==========================================

// Member: Fetch only their own active workout plan.
router.get(
  '/my-plan',
  allowRoles(UserRole.MEMBER),
  getMyWorkoutPlanHandler,
);

// Member: Fetch workout progress.
router.get(
  '/my-progress',
  allowRoles(UserRole.MEMBER),
  getMyWorkoutProgressHandler,
);

// Member: Update exercise progress.
router.patch(
  '/my-progress',
  allowRoles(UserRole.MEMBER),
  updateMyExerciseProgressHandler,
);

// ==========================================
// WORKOUT PLAN ROUTES
// ==========================================

// Create and assign a workout plan.
router.post(
  '/',
  allowRoles(
    UserRole.SUPER_ADMIN,
    UserRole.BRANCH_ADMIN,
    UserRole.TRAINER,
  ),
  validateCreateWorkoutPlan,
  createWorkoutPlanHandler,
);

// Fetch workout plan history of a member.
router.get(
  '/member/:memberId',
  allowRoles(
    UserRole.SUPER_ADMIN,
    UserRole.BRANCH_ADMIN,
    UserRole.TRAINER,
  ),
  getMemberWorkoutPlansHandler,
);

// Update an existing workout plan.
router.put(
  '/:id',
  allowRoles(
    UserRole.SUPER_ADMIN,
    UserRole.BRANCH_ADMIN,
    UserRole.TRAINER,
  ),
  validateUpdateWorkoutPlan,
  updateWorkoutPlanHandler,
);

export default router;
