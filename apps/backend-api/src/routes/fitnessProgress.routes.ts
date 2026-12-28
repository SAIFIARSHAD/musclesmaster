
import { Router } from 'express';

import { authenticate } from '../middlewares/auth.middleware';
import { allowRoles } from '../middlewares/role.middleware';

import {
  createProgress,
  getMemberProgress,
  getMyProgress,
} from '../controllers/fitnessProgress.controller';

import { UserRole } from '../constants/roles.enum';

const router = Router();

router.use(authenticate);

// Member: View own progress history.
router.get(
  '/me',
  allowRoles(UserRole.MEMBER),
  getMyProgress,
);

// Trainer / Branch Admin / Super Admin: Record progress.
router.post(
  '/member/:memberId',
  allowRoles(
    UserRole.TRAINER,
    UserRole.BRANCH_ADMIN,
    UserRole.SUPER_ADMIN,
  ),
  createProgress,
);

// Trainer / Branch Admin / Super Admin: View member history.
router.get(
  '/member/:memberId',
  allowRoles(
    UserRole.TRAINER,
    UserRole.BRANCH_ADMIN,
    UserRole.SUPER_ADMIN,
  ),
  getMemberProgress,
);

export default router;
