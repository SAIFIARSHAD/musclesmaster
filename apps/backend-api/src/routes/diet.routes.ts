
import { Router } from 'express';

import {
  createDietPlanHandler,
  getMyDietPlanHandler,
  getMemberDietPlansHandler,
  getDietPlanByIdHandler,
  updateDietPlanHandler,
  deleteDietPlanHandler,
  getTrainerDietPlansHandler,
} from '../controllers/diet.controller';

import { authenticate } from '../middlewares/auth.middleware';
import { allowRoles } from '../middlewares/role.middleware';
import { UserRole } from '../constants/roles.enum';

import {
  validateCreateDietPlan,
  validateUpdateDietPlan,
} from '../validators/diet.validator';

const router = Router();

// All diet APIs require authentication.
router.use(authenticate);

// Member: Fetch only their own active diet plan.
router.get(
  '/my-plan',
  allowRoles(UserRole.MEMBER),
  getMyDietPlanHandler,
);

// Trainer: Fetch their assigned diet plans.
router.get(
  '/trainer/my-plans',
  allowRoles(UserRole.TRAINER),
  getTrainerDietPlansHandler,
);

// Create and assign a diet plan.
router.post(
  '/',
  allowRoles(
    UserRole.SUPER_ADMIN,
    UserRole.BRANCH_ADMIN,
    UserRole.TRAINER,
  ),
  validateCreateDietPlan,
  createDietPlanHandler,
);

// Fetch diet plan history of a member.
router.get(
  '/member/:memberId',
  allowRoles(
    UserRole.SUPER_ADMIN,
    UserRole.BRANCH_ADMIN,
    UserRole.TRAINER,
  ),
  getMemberDietPlansHandler,
);

// Update an existing diet plan.
router.put(
  '/:id',
  allowRoles(
    UserRole.SUPER_ADMIN,
    UserRole.BRANCH_ADMIN,
    UserRole.TRAINER,
  ),
  validateUpdateDietPlan,
  updateDietPlanHandler,
);

// Deactivate an existing diet plan.
router.delete(
  '/:id',
  allowRoles(
    UserRole.SUPER_ADMIN,
    UserRole.BRANCH_ADMIN,
    UserRole.TRAINER,
  ),
  deleteDietPlanHandler,
);

// Get a particular diet plan by ID.
router.get(
  '/:id',
  allowRoles(
    UserRole.SUPER_ADMIN,
    UserRole.BRANCH_ADMIN,
    UserRole.TRAINER,
  ),
  getDietPlanByIdHandler,
);

export default router;
