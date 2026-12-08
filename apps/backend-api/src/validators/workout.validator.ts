
import { Request, Response, NextFunction } from 'express';

const nonEmpty = (value: unknown): value is string =>
  typeof value === 'string' && value.trim().length > 0;

function sendError(res: Response, message: string) {
  return res.status(400).json({
    success: false,
    message,
  });
}

const createAllowedFields = [
  'memberId',
  'name',
  'description',
  'startDate',
  'endDate',
  'days',
];

const updateAllowedFields = [
  'name',
  'description',
  'startDate',
  'endDate',
  'days',
];

function isValidDate(value: unknown): boolean {
  if (typeof value !== 'string' && !(value instanceof Date)) {
    return false;
  }

  const date = new Date(value);
  return !Number.isNaN(date.getTime());
}

function validateDays(value: unknown): string | null {
  if (!Array.isArray(value) || value.length === 0) {
    return 'At least one workout day is required';
  }

  const usedDays = new Set<number>();

  for (let i = 0; i < value.length; i++) {
    const day = value[i];

    if (!day || typeof day !== 'object' || Array.isArray(day)) {
      return `Invalid workout day at position ${i + 1}`;
    }

    if (
      !Number.isInteger(day.dayOfWeek) ||
      day.dayOfWeek < 1 ||
      day.dayOfWeek > 7
    ) {
      return 'dayOfWeek must be between 1 (Monday) and 7 (Sunday)';
    }

    if (usedDays.has(day.dayOfWeek)) {
      return `Duplicate workout day: ${day.dayOfWeek}`;
    }

    usedDays.add(day.dayOfWeek);

    if (typeof day.isRestDay !== 'boolean') {
      return `isRestDay must be true or false for day ${day.dayOfWeek}`;
    }

    if (
      day.title !== undefined &&
      typeof day.title !== 'string'
    ) {
      return 'Workout day title must be a string';
    }

    if (
      day.trainerNotes !== undefined &&
      typeof day.trainerNotes !== 'string'
    ) {
      return 'Trainer notes must be a string';
    }

    if (!Array.isArray(day.exercises)) {
      return `Exercises must be an array for day ${day.dayOfWeek}`;
    }

    if (day.isRestDay && day.exercises.length > 0) {
      return `Rest day ${day.dayOfWeek} cannot contain exercises`;
    }

    if (!day.isRestDay && day.exercises.length === 0) {
      return `Workout day ${day.dayOfWeek} must contain at least one exercise`;
    }

    for (let j = 0; j < day.exercises.length; j++) {
      const exercise = day.exercises[j];

      if (
        !exercise ||
        typeof exercise !== 'object' ||
        Array.isArray(exercise)
      ) {
        return `Invalid exercise in workout day ${day.dayOfWeek}`;
      }

      if (!nonEmpty(exercise.name)) {
        return `Exercise name is required in workout day ${day.dayOfWeek}`;
      }

      if (
        !Number.isInteger(exercise.sets) ||
        exercise.sets < 1
      ) {
        return 'Exercise sets must be a positive whole number';
      }

      if (
        typeof exercise.reps !== 'string' ||
        !exercise.reps.trim()
      ) {
        return 'Exercise reps are required';
      }

      if (
        exercise.restSeconds !== undefined &&
        (
          !Number.isInteger(exercise.restSeconds) ||
          exercise.restSeconds < 0
        )
      ) {
        return 'Rest seconds must be a non-negative whole number';
      }

      if (
        exercise.description !== undefined &&
        typeof exercise.description !== 'string'
      ) {
        return 'Exercise description must be a string';
      }

      if (
        exercise.instructions !== undefined &&
        typeof exercise.instructions !== 'string'
      ) {
        return 'Exercise instructions must be a string';
      }
    }
  }

  return null;
}

function validateWorkoutFields(
  body: Record<string, unknown>,
  res: Response,
  isUpdate: boolean,
): boolean {
  const allowedFields = isUpdate
    ? updateAllowedFields
    : createAllowedFields;

  const hasAllowedField = allowedFields.some(
    (field) => body[field] !== undefined,
  );

  if (isUpdate && !hasAllowedField) {
    sendError(res, 'At least one workout plan field is required');
    return false;
  }

  if (!isUpdate || body.memberId !== undefined) {
    if (!nonEmpty(body.memberId)) {
      sendError(res, 'Member ID is required');
      return false;
    }
  }

  if (!isUpdate || body.name !== undefined) {
    if (!nonEmpty(body.name)) {
      sendError(res, 'Workout plan name is required');
      return false;
    }

    if (body.name.trim().length > 100) {
      sendError(res, 'Workout plan name cannot exceed 100 characters');
      return false;
    }
  }

  if (
    body.description !== undefined &&
    typeof body.description !== 'string'
  ) {
    sendError(res, 'Description must be a string');
    return false;
  }

  if (!isUpdate || body.startDate !== undefined) {
    if (!isValidDate(body.startDate)) {
      sendError(res, 'Please provide a valid start date');
      return false;
    }
  }

  if (body.endDate !== undefined) {
    if (!isValidDate(body.endDate)) {
      sendError(res, 'Please provide a valid end date');
      return false;
    }

if (body.startDate !== undefined) {
  const startTimestamp = new Date(
    body.startDate as string | Date,
  ).getTime();

  const endTimestamp = new Date(
    body.endDate as string | Date,
  ).getTime();

  if (endTimestamp < startTimestamp) {
    sendError(res, 'End date cannot be before start date');
    return false;
  }
}
  }

  if (!isUpdate || body.days !== undefined) {
    const daysError = validateDays(body.days);

    if (daysError) {
      sendError(res, daysError);
      return false;
    }
  }

  const unknownFields = Object.keys(body).filter(
    (field) => !allowedFields.includes(field),
  );

  if (unknownFields.length > 0) {
    sendError(
      res,
      `Unsupported field(s): ${unknownFields.join(', ')}`,
    );
    return false;
  }

  return true;
}

export function validateCreateWorkoutPlan(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  if (!validateWorkoutFields(req.body, res, false)) return;

  next();
}

export function validateUpdateWorkoutPlan(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  if (!validateWorkoutFields(req.body, res, true)) return;

  next();
}
