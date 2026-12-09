
import { Router } from 'express';

import {
  createWorkoutPlanHandler,
  getMyWorkoutPlanHandler,
  getMemberWorkoutPlansHandler,
  updateWorkoutPlanHandler,
  getMyWorkoutProgressHandler,
updateMyExerciseProgressHandler,
} from '../controllers/workout.controller';

import { authenticate } from '../middlewares/auth.middleware';
import { allowRoles } from '../middlewares/role.middleware';
import { UserRole } from '../constants/roles.enum';

import {
  validateCreateWorkoutPlan,
  validateUpdateWorkoutPlan,
} from '../validators/workout.validator';

const router = Router();

// All workout APIs require authentication.
router.use(authenticate);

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

// Create and assign a workout plan.
// Super Admin, Branch Admin and assigned Trainer.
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
