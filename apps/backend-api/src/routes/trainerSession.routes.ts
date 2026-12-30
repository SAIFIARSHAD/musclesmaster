import { Router } from 'express';

import {
  createSession,
  getSessions,
  getSessionById,
  updateSession,
  completeSession,
  cancelSession,
  getMySessions,
} from '../controllers/trainerSession.controller';

import { authenticate } from '../middlewares/auth.middleware';
import { allowRoles } from '../middlewares/role.middleware';
import { UserRole } from '../constants/roles.enum';

import {
  validateCreateTrainerSession,
  validateUpdateTrainerSession,
} from '../validators/trainerSession.validator';

const router = Router();

router.use(authenticate);

router.get(
  '/my-sessions',
  allowRoles(UserRole.MEMBER),
  getMySessions,
);

router.use(allowRoles(UserRole.TRAINER));

// Get trainer's scheduled sessions.
router.get('/', getSessions);

// Create a training session.
router.post(
  '/',
  validateCreateTrainerSession,
  createSession,
);

// Get session details.
router.get('/:id', getSessionById);

// Update session details.
router.put(
  '/:id',
  validateUpdateTrainerSession,
  updateSession,
);

// Cancel a training session.
router.patch('/:id/cancel', cancelSession);

// Mark a training session as completed.
router.patch('/:id/complete', completeSession);

export default router;
