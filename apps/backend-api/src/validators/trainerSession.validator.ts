
import { Request, Response, NextFunction } from 'express';
import {
  TrainerSessionType,
} from '../models/TrainerSession.model';

const allowedCreateFields = [
  'memberId',
  'title',
  'sessionType',
  'startAt',
  'endAt',
  'notes',
];

const allowedUpdateFields = [
  'title',
  'sessionType',
  'startAt',
  'endAt',
  'notes',
];

const nonEmpty = (value: unknown): boolean =>
  typeof value === 'string' && value.trim().length > 0;

const sendError = (res: Response, message: string) =>
  res.status(400).json({
    success: false,
    message,
  });

const isValidObjectId = (value: unknown): boolean =>
  typeof value === 'string' &&
  /^[0-9a-fA-F]{24}$/.test(value);

const isValidDate = (value: unknown): boolean =>
  typeof value === 'string' &&
  !Number.isNaN(Date.parse(value));


const validateSessionFields = (
  body: Record<string, unknown>,
  isUpdate = false,
): string | null => {
  const allowedFields = isUpdate
    ? allowedUpdateFields
    : allowedCreateFields;

  // Check unsupported fields
  const unknownFields = Object.keys(body).filter(
    (field) => !allowedFields.includes(field),
  );

  if (unknownFields.length > 0) {
    return `Unsupported fields: ${unknownFields.join(', ')}`;
  }

  // Validate memberId (required only during creation)
  if (!isUpdate && !isValidObjectId(body.memberId)) {
    return 'Valid memberId is required';
  }

  // Validate title
  if ('title' in body) {
    if (
      typeof body.title !== 'string' ||
      body.title.trim().length === 0 ||
      body.title.trim().length > 120
    ) {
      return 'Title is required and must not exceed 120 characters';
    }
  } else if (!isUpdate) {
    return 'Title is required';
  }

  // Validate sessionType
  if ('sessionType' in body) {
    if (
      typeof body.sessionType !== 'string' ||
      !Object.values(TrainerSessionType).includes(
        body.sessionType as TrainerSessionType,
      )
    ) {
      return 'Invalid sessionType';
    }
  }

  // Validate startAt
  if (!isUpdate && !('startAt' in body)) {
    return 'startAt is required';
  }

  if ('startAt' in body && !isValidDate(body.startAt)) {
    return 'Valid startAt date is required';
  }

  // Validate endAt
  if (!isUpdate && !('endAt' in body)) {
    return 'endAt is required';
  }

  if ('endAt' in body && !isValidDate(body.endAt)) {
    return 'Valid endAt date is required';
  }

  // Validate session timing
  if ('startAt' in body && 'endAt' in body) {
    const startAt = new Date(body.startAt as string);
    const endAt = new Date(body.endAt as string);

    if (startAt >= endAt) {
      return 'endAt must be later than startAt';
    }
  }

  // Validate notes
  if ('notes' in body) {
    if (
      typeof body.notes !== 'string' ||
      body.notes.length > 1000
    ) {
      return 'Notes must be a string and must not exceed 1000 characters';
    }
  }

  // Update request must contain at least one field
  if (isUpdate && Object.keys(body).length === 0) {
    return 'At least one field is required for update';
  }

  return null;
};


export const validateCreateTrainerSession = (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  const error = validateSessionFields(req.body);

  if (error) {
    return sendError(res, error);
  }

  next();
};

export const validateUpdateTrainerSession = (
  req: Request,
  res: Response,
  next: NextFunction,
) => {
  const error = validateSessionFields(req.body, true);

  if (error) {
    return sendError(res, error);
  }

  next();
};
