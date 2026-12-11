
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
  'category',
  'muscleGroup',
  'equipment',
  'instructions',
  'imageUrl',
];

const updateAllowedFields = [
  'name',
  'description',
  'category',
  'muscleGroup',
  'equipment',
  'instructions',
  'imageUrl',
];

function validateStringArray(
  value: unknown,
  fieldName: string,
  required: boolean,
): string | null {
  if (value === undefined && !required) {
    return null;
  }

  if (!Array.isArray(value)) {
    return `${fieldName} must be an array`;
  }

  if (required && value.length === 0) {
    return `${fieldName} must contain at least one item`;
  }

  for (const item of value) {
    if (!nonEmpty(item)) {
      return `${fieldName} must contain only non-empty strings`;
    }

    if (item.trim().length > 80) {
      return `${fieldName} items cannot exceed 80 characters`;
    }
  }

  return null;
}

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

function validateExerciseFields(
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
    sendError(res, 'At least one exercise field is required');
    return false;
  }

  // Name
  if (!isUpdate || body.name !== undefined) {
    if (!nonEmpty(body.name)) {
      sendError(res, 'Exercise name is required');
      return false;
    }

    if (body.name.trim().length > 120) {
      sendError(res, 'Exercise name cannot exceed 120 characters');
      return false;
    }
  }

  // Category
  if (!isUpdate || body.category !== undefined) {
    if (!nonEmpty(body.category)) {
      sendError(res, 'Exercise category is required');
      return false;
    }

    if (body.category.trim().length > 80) {
      sendError(res, 'Exercise category cannot exceed 80 characters');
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

  // Muscle groups
  if (!isUpdate || body.muscleGroup !== undefined) {
    const muscleGroupError = validateStringArray(
      body.muscleGroup,
      'Muscle groups',
      true,
    );

    if (muscleGroupError) {
      sendError(res, muscleGroupError);
      return false;
    }
  }

  // Equipment
  const equipmentError = validateStringArray(
    body.equipment,
    'Equipment',
    false,
  );

  if (equipmentError) {
    sendError(res, equipmentError);
    return false;
  }

  // Instructions
  const instructionsError = validateOptionalString(
    body.instructions,
    'Instructions',
    2000,
  );

  if (instructionsError) {
    sendError(res, instructionsError);
    return false;
  }

  // Image URL
  if (body.imageUrl !== undefined && body.imageUrl !== null) {
    if (typeof body.imageUrl !== 'string') {
      sendError(res, 'Image URL must be a string or null');
      return false;
    }

    if (body.imageUrl.trim().length > 2048) {
      sendError(res, 'Image URL cannot exceed 2048 characters');
      return false;
    }
  }

  // Reject unsupported fields, including scope, branchId,
  // createdBy and isActive.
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
 * POST /api/workouts/exercises
 */
export function validateCreateExercise(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  if (!validateExerciseFields(req.body, res, false)) {
    return;
  }

  next();
}

/**
 * PUT /api/workouts/exercises/:id
 */
export function validateUpdateExercise(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  if (!validateExerciseFields(req.body, res, true)) {
    return;
  }

  next();
}

/**
 * PATCH /api/workouts/exercises/:id/status
 */
export function validateExerciseStatus(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  const body = req.body as Record<string, unknown>;

  const unknownFields = Object.keys(body).filter(
    (field) => field !== 'isActive',
  );

  if (unknownFields.length > 0) {
    sendError(
      res,
      `Unsupported field(s): ${unknownFields.join(', ')}`,
    );
    return;
  }

  if (typeof body.isActive !== 'boolean') {
    sendError(res, 'isActive must be a boolean');
    return;
  }

  next();
}
