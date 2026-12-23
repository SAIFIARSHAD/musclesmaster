
import { Request, Response, NextFunction } from 'express';
import { MealType } from '../models/DietPlan.model';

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
  'memberIds',
  'name',
  'description',
  'startDate',
  'endDate',
  'targetNutrition',
  'days',
];

const updateAllowedFields = [
  'memberIds',
  'name',
  'description',
  'startDate',
  'endDate',
  'targetNutrition',
  'days',
];

function isValidObjectId(value: unknown): boolean {
  return (
    typeof value === 'string' &&
    /^[0-9a-fA-F]{24}$/.test(value.trim())
  );
}

function validateMemberIds(
  memberIds: unknown,
): string | null {
  if (!Array.isArray(memberIds) || memberIds.length === 0) {
    return 'At least one member ID is required';
  }

  const usedIds = new Set<string>();

  for (const id of memberIds) {
    if (!isValidObjectId(id)) {
      return 'One or more member IDs are invalid';
    }

    const normalizedId = (id as string).trim().toLowerCase();

    if (usedIds.has(normalizedId)) {
      return 'Duplicate member IDs are not allowed';
    }

    usedIds.add(normalizedId);
  }

  return null;
}

function isValidDate(value: unknown): boolean {
  if (typeof value !== 'string' && !(value instanceof Date)) {
    return false;
  }

  return !Number.isNaN(new Date(value).getTime());
}

const nutritionFields = [
  'calories',
  'protein',
  'carbs',
  'fat',
];

function validateNutrition(value: unknown): string | null {
  if (!value || typeof value !== 'object' || Array.isArray(value)) {
    return 'Daily nutrition must be a valid object';
  }

  const nutrition = value as Record<string, unknown>;

  for (const field of nutritionFields) {
    if (
      nutrition[field] !== undefined &&
      (
        typeof nutrition[field] !== 'number' ||
        !Number.isFinite(nutrition[field] as number) ||
        (nutrition[field] as number) < 0
      )
    ) {
      return `${field} must be a valid non-negative number`;
    }
  }

  const unknownFields = Object.keys(nutrition).filter(
    (field) => !nutritionFields.includes(field),
  );

  if (unknownFields.length > 0) {
    return `Unsupported nutrition field(s): ${unknownFields.join(', ')}`;
  }

  return null;
}

function validateDays(value: unknown): string | null {
  if (!Array.isArray(value) || value.length === 0) {
    return 'At least one diet plan day is required';
  }

  const usedDays = new Set<number>();

  for (let i = 0; i < value.length; i++) {
    const day = value[i];

    if (!day || typeof day !== 'object' || Array.isArray(day)) {
      return `Invalid diet day at position ${i + 1}`;
    }

    if (
      !Number.isInteger(day.dayOfWeek) ||
      day.dayOfWeek < 1 ||
      day.dayOfWeek > 7
    ) {
      return 'dayOfWeek must be between 1 (Monday) and 7 (Sunday)';
    }

    if (usedDays.has(day.dayOfWeek)) {
      return `Duplicate diet plan day: ${day.dayOfWeek}`;
    }

    usedDays.add(day.dayOfWeek);

    if (
      day.title !== undefined &&
      typeof day.title !== 'string'
    ) {
      return 'Diet day title must be a string';
    }

    if (
      day.trainerNotes !== undefined &&
      typeof day.trainerNotes !== 'string'
    ) {
      return 'Trainer notes must be a string';
    }

    if (!Array.isArray(day.meals) || day.meals.length === 0) {
      return `At least one meal is required for day ${day.dayOfWeek}`;
    }

    const usedMeals = new Set<string>();

    for (let j = 0; j < day.meals.length; j++) {
      const meal = day.meals[j];

      if (!meal || typeof meal !== 'object' || Array.isArray(meal)) {
        return `Invalid meal in diet day ${day.dayOfWeek}`;
      }

      if (!Object.values(MealType).includes(meal.mealType)) {
        return `Invalid meal type in diet day ${day.dayOfWeek}`;
      }

      if (usedMeals.has(meal.mealType)) {
        return `Duplicate meal type ${meal.mealType} in day ${day.dayOfWeek}`;
      }

      usedMeals.add(meal.mealType);

      if (
        meal.time !== undefined &&
        typeof meal.time !== 'string'
      ) {
        return 'Meal time must be a string';
      }

      if (
        meal.notes !== undefined &&
        typeof meal.notes !== 'string'
      ) {
        return 'Meal notes must be a string';
      }

      if (
        !Array.isArray(meal.foodItems) ||
        meal.foodItems.length === 0
      ) {
        return `${meal.mealType} must contain at least one food item`;
      }

      for (let k = 0; k < meal.foodItems.length; k++) {
        const food = meal.foodItems[k];

        if (!food || typeof food !== 'object' || Array.isArray(food)) {
          return `Invalid food item in ${meal.mealType}`;
        }

        if (!nonEmpty(food.name)) {
          return `Food item name is required in ${meal.mealType}`;
        }

        if (!nonEmpty(food.quantity)) {
          return `Food quantity is required for ${food.name}`;
        }

        for (const field of nutritionFields) {
          if (
            typeof food[field] !== 'number' ||
            !Number.isFinite(food[field]) ||
            food[field] < 0
          ) {
            return `${field} must be a non-negative number for ${food.name}`;
          }
        }

        if (
          food.instructions !== undefined &&
          typeof food.instructions !== 'string'
        ) {
          return 'Food instructions must be a string';
        }
      }
    }
  }

  return null;
}

function validateDietFields(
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
    sendError(res, 'At least one diet plan field is required');
    return false;
  }

  // CREATE: accept either memberId or memberIds.
  if (!isUpdate) {
    if (
      body.memberId !== undefined &&
      body.memberIds !== undefined
    ) {
      sendError(
        res,
        'Provide either memberId or memberIds, not both',
      );
      return false;
    }

    if (body.memberIds !== undefined) {
      const memberError = validateMemberIds(body.memberIds);

      if (memberError) {
        sendError(res, memberError);
        return false;
      }
    } else {
      if (!isValidObjectId(body.memberId)) {
        sendError(res, 'A valid member ID is required');
        return false;
      }
    }
  }

  // UPDATE: memberIds is optional, but if provided it must be valid.
  if (isUpdate && body.memberIds !== undefined) {
    const memberError = validateMemberIds(body.memberIds);

    if (memberError) {
      sendError(res, memberError);
      return false;
    }
  }

  if (!isUpdate || body.name !== undefined) {
    if (!nonEmpty(body.name)) {
      sendError(res, 'Diet plan name is required');
      return false;
    }

    if (body.name.trim().length > 100) {
      sendError(res, 'Diet plan name cannot exceed 100 characters');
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
  }

  if (
    body.startDate !== undefined &&
    body.endDate !== undefined
  ) {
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

  if (body.targetNutrition !== undefined) {
    const nutritionError = validateNutrition(body.targetNutrition);

    if (nutritionError) {
      sendError(res, nutritionError);
      return false;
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

export function validateCreateDietPlan(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  if (!validateDietFields(req.body, res, false)) return;

  next();
}

export function validateUpdateDietPlan(
  req: Request,
  res: Response,
  next: NextFunction,
) {
  if (!validateDietFields(req.body, res, true)) return;

  next();
}
