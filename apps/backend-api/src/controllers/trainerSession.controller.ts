
import { Request, Response } from 'express';
import {
  createTrainerSession,
  getTrainerSessions,
  getTrainerSessionById,
  updateTrainerSession,
  cancelTrainerSession,
  completeTrainerSession,
  TrainerSessionActor,
  getMyTrainerSessions,
} from '../services/trainerSession.service';

const getSessionId = (req: Request): string => {
  const id = req.params.id;

  if (Array.isArray(id)) {
    return id[0] || '';
  }

  return id || '';
};

interface  AuthenticatedRequest extends Request {
  user?: {
    userId?: string;
    id?: string;
    role: TrainerSessionActor['role'];
    branchId?: string;
  };
}

const getActor = (req: AuthenticatedRequest): TrainerSessionActor => {
  const userId = req.user?.userId || req.user?.id;

  if (!userId) {
    throw new Error('Authentication required');
  }

  return {
    userId,
    role: req.user!.role,
    branchId: req.user!.branchId,
  };
};

const handleError = (res: Response, error: unknown) => {
  const message =
    error instanceof Error
      ? error.message
      : 'Unable to process request';

  const status =
    message === 'Authentication required'
      ? 401
      : message.includes('not found')
        ? 404
        : message.includes('not authorized') ||
            message.includes('Only trainers')
          ? 403
          : 400;

  return res.status(status).json({
    success: false,
    message,
  });
};

export const createSession = async (
  req: AuthenticatedRequest,
  res: Response,
) => {
  try {
    const actor = getActor(req);
    const session = await createTrainerSession(req.body, actor);

    return res.status(201).json({
      success: true,
      message: 'Training session scheduled successfully',
      data: session,
    });
  } catch (error) {
    return handleError(res, error);
  }
};

export const getSessions = async (
  req: AuthenticatedRequest,
  res: Response,
) => {
  try {
    const actor = getActor(req);
    const sessions = await getTrainerSessions(actor);

    return res.status(200).json({
      success: true,
      message: 'Training sessions fetched successfully',
      data: sessions,
    });
  } catch (error) {
    return handleError(res, error);
  }
};

export const getSessionById = async (
  req: AuthenticatedRequest,
  res: Response,
) => {
  try {
    const actor = getActor(req);
    const session = await getTrainerSessionById(
      getSessionId(req),
      actor,
    );

    return res.status(200).json({
      success: true,
      message: 'Training session fetched successfully',
      data: session,
    });
  } catch (error) {
    return handleError(res, error);
  }
};

export const updateSession = async (
  req: AuthenticatedRequest,
  res: Response,
) => {
  try {
    const actor = getActor(req);
    const session = await updateTrainerSession(
      getSessionId(req),
      req.body,
      actor,
    );

    return res.status(200).json({
      success: true,
      message: 'Training session updated successfully',
      data: session,
    });
  } catch (error) {
    return handleError(res, error);
  }
};

export const cancelSession = async (
  req: AuthenticatedRequest,
  res: Response,
) => {
  try {
    const actor = getActor(req);
    const session = await cancelTrainerSession(
     getSessionId(req), 
      actor,
    );

    return res.status(200).json({
      success: true,
      message: 'Training session cancelled successfully',
      data: session,
    });
  } catch (error) {
    return handleError(res, error);
  }
};

export const completeSession = async (
  req: AuthenticatedRequest,
  res: Response,
) => {
  try {
    const actor = getActor(req);

    const session = await completeTrainerSession(
      getSessionId(req),
      actor,
    );

    return res.status(200).json({
      success: true,
      message: 'Training session completed successfully',
      data: session,
    });
  } catch (error) {
    return handleError(res, error);
  }
};

export const getMySessions = async (
  req: AuthenticatedRequest,
  res: Response,
) => {
  try {
    const actor = getActor(req);
    const sessions = await getMyTrainerSessions(actor);

    return res.status(200).json({
      success: true,
      message: 'Your training sessions fetched successfully',
      data: sessions,
    });
  } catch (error) {
    return handleError(res, error);
  }
};