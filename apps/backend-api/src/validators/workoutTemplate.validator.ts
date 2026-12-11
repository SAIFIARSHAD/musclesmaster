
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
  'name',
  'description',
  'days',
];

const updateAllowedFields = [
  'name',
  'description',
  'days',
];

function validateOptionalString(
  value: unknown,
  fieldName: string,
  maxLength: number,
): string | null {
  if (value === undefined) {
    return null;
  }

  if (typeof value !== 'string') {
    return `${fieldName} must be a string`;
  }

  if (value.trim().length > maxLength) {
    return `${fieldName} cannot exceed ${maxLength} characters`;
  }

  return null;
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

    const dayData = day as Record<string, unknown>;

    const allowedDayFields = [
      'dayOfWeek',
      'title',
      'isRestDay',
      'exercises',
      'trainerNotes',
    ];

    const unknownDayFields = Object.keys(dayData).filter(
      (field) => !allowedDayFields.includes(field),
    );

    if (unknownDayFields.length > 0) {
      return `Unsupported workout day field(s): ${unknownDayFields.join(', ')}`;
    }

    if (
      !Number.isInteger(dayData.dayOfWeek) ||
      (dayData.dayOfWeek as number) < 1 ||
      (dayData.dayOfWeek as number) > 7
    ) {
      return 'dayOfWeek must be between 1 (Monday) and 7 (Sunday)';
    }

    const dayOfWeek = dayData.dayOfWeek as number;

    if (usedDays.has(dayOfWeek)) {
      return `Duplicate workout day: ${dayOfWeek}`;
    }

    usedDays.add(dayOfWeek);

    if (typeof dayData.isRestDay !== 'boolean') {
      return `isRestDay must be true or false for day ${dayOfWeek}`;
    }

    const titleError = validateOptionalString(
      dayData.title,
      'Workout day title',
      100,
    );

    if (titleError) {
      return titleError;
    }

    const notesError = validateOptionalString(
      dayData.trainerNotes,
      'Trainer notes',
      1000,
    );

    if (notesError) {
      return notesError;
    }

    if (!Array.isArray(dayData.exercises)) {
      return `Exercises must be an array for day ${dayOfWeek}`;
    }

    if (dayData.isRestDay && dayData.exercises.length > 0) {
      return `Rest day ${dayOfWeek} cannot contain exercises`;
    }

    if (!dayData.isRestDay && dayData.exercises.length === 0) {
      return `Workout day ${dayOfWeek} must contain at least one exercise`;
    }

    for (let j = 0; j < dayData.exercises.length; j++) {
      const exercise = dayData.exercises[j];

      if (
        !exercise ||
        typeof exercise !== 'object' ||
        Array.isArray(exercise)
      ) {
        return `Invalid exercise in workout day ${dayOfWeek}`;
      }

      const exerciseData = exercise as Record<string, unknown>;

      const allowedExerciseFields = [
        'name',
        'description',
        'sets',
        'reps',
        'restSeconds',
        'instructions',
      ];

      const unknownExerciseFields = Object.keys(exerciseData).filter(
        (field) => !allowedExerciseFields.includes(field),
      );

      if (unknownExerciseFields.length > 0) {
        return `Unsupported exercise field(s): ${unknownExerciseFields.join(', ')}`;
      }

      if (!nonEmpty(exerciseData.name)) {
        return `Exercise name is required in workout day ${dayOfWeek}`;
      }

      if (exerciseData.name.trim().length > 120) {
        return 'Exercise name cannot exceed 120 characters';
      }

      if (
        !Number.isInteger(exerciseData.sets) ||
        (exerciseData.sets as number) < 1
      ) {
        return 'Exercise sets must be a positive whole number';
      }

      if (
        !nonEmpty(exerciseData.reps) ||
        exerciseData.reps.trim().length > 50
      ) {
        return 'Exercise reps are required and cannot exceed 50 characters';
      }

      if (
        exerciseData.restSeconds !== undefined &&
        (
          !Number.isInteger(exerciseData.restSeconds) ||
          (exerciseData.restSeconds as number) < 0
        )
      ) {
        return 'Rest seconds must be a non-negative whole number';
      }

      const descriptionError = validateOptionalString(
        exerciseData.description,
        'Exercise description',
        1000,
      );

      if (descriptionError) {
        return descriptionError;
      }

      const instructionsError = validateOptionalString(
        exerciseData.instructions,
        'Exercise instructions',
        2000,
      );

      if (instructionsError) {
        return instructionsError;
      }
    }
  }

  return null;
}

function validateWorkoutTemplateFields(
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
    sendError(
      res,
      'At least one workout template field is required',
    );
    return false;
  }

  // Template name
  if (!isUpdate || body.name !== undefined) {
    if (!nonEmpty(body.name)) {
      sendError(res, 'Workout template name is required');
      return false;
    }

    if (body.name.trim().length > 120) {
      sendError(
        res,
        'Workout template name cannot exceed 120 characters',
      );
      return false;
    }
  }

  // Description
  const descriptionError = validateOptionalString(
    body.description,
    'Description',
    1000,
  );

  if (descriptionError) {
    sendError(res, descriptionError);
    return false;
  }

  // Workout days
  if (!isUpdate || body.days !== undefined) {
    const daysError = validateDays(body.days);

    if (daysError) {
      sendError(res, daysError);
      return false;
    }
  }

  // Reject trainerId, branchId, isActive and other unsupported fields.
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

/**
 * POST /api/workouts/templates
 */
export function validateCreateWorkoutTemplate(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  if (!validateWorkoutTemplateFields(req.body, res, false)) {
    return;
  }

  next();
}

/**
 * PUT /api/workouts/templates/:id
 */
export function validateUpdateWorkoutTemplate(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  if (!validateWorkoutTemplateFields(req.body, res, true)) {
    return;
  }

  next();
}
