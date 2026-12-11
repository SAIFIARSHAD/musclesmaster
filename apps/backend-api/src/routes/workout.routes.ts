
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

const router = Router();

// All workout and exercise APIs require authentication.
router.use(authenticate);

const exerciseAccessRoles = [
  UserRole.SUPER_ADMIN,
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
// Scope and branch are decided by backend based on actor role.
router.post(
  '/exercises',
  allowRoles(...exerciseAccessRoles),
  validateCreateExercise,
  createExerciseHandler,
);

// Update an exercise.
// Service checks ownership and exercise scope.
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
// MEMBER WORKOUT ROUTES
// ==========================================

// Member: Fetch only their own active workout plan.
router.get(
  '/my-plan',
  allowRoles(UserRole.MEMBER),
  getMyWorkoutPlanHandler,
);

router.get(
  '/my-progress',
  allowRoles(UserRole.MEMBER),
  getMyWorkoutProgressHandler,
);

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
// Service verifies branch and trainer ownership.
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
