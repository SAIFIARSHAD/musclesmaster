import mongoose, { Schema, Document } from 'mongoose';

export enum DietPlanStatus {
  ACTIVE = 'ACTIVE',
  INACTIVE = 'INACTIVE',
  COMPLETED = 'COMPLETED',
}

export enum MealType {
  BREAKFAST = 'BREAKFAST',
  LUNCH = 'LUNCH',
  SNACKS = 'SNACKS',
  DINNER = 'DINNER',
}

export interface IDietNutrition {
  calories: number;
  protein: number;
  carbs: number;
  fat: number;
}

export interface IDietFoodItem extends IDietNutrition {
  _id?: mongoose.Types.ObjectId;
  name: string;
  quantity: string;
  instructions?: string;
}

export interface IDietMeal {
  _id?: mongoose.Types.ObjectId;
  mealType: MealType;
  time?: string;
  foodItems: IDietFoodItem[];
  notes?: string;
}

export interface IDietDay {
  dayOfWeek: number;
  title?: string;
  meals: IDietMeal[];
  nutritionSummary: IDietNutrition;
  trainerNotes?: string;
  }

export interface IDietPlan extends Document {
  memberId: mongoose.Types.ObjectId;
  trainerId: mongoose.Types.ObjectId;
  branchId: mongoose.Types.ObjectId;
  assignmentGroupId?: string;

  name: string;
  description?: string;

  startDate: Date;
  endDate?: Date;

  targetNutrition: IDietNutrition;

  days: IDietDay[];
  status: DietPlanStatus;

  createdAt: Date;
  updatedAt: Date;
}

const nutritionSchema = {
  calories: {
    type: Number,
    required: true,
    min: 0,
    default: 0,
  },
  protein: {
    type: Number,
    required: true,
    min: 0,
    default: 0,
  },
  carbs: {
    type: Number,
    required: true,
    min: 0,
    default: 0,
  },
  fat: {
    type: Number,
    required: true,
    min: 0,
    default: 0,
  },
};

const foodItemSchema = new Schema<IDietFoodItem>(
  {
    name: {
      type: String,
      required: true,
      trim: true,
    },
    quantity: {
      type: String,
      required: true,
      trim: true,
    },
    ...nutritionSchema,
    instructions: {
      type: String,
      trim: true,
    },
  },
  { _id: true },
);

const mealSchema = new Schema<IDietMeal>(
  {
    mealType: {
      type: String,
      enum: Object.values(MealType),
      required: true,
    },
    time: {
      type: String,
      trim: true,
    },
    foodItems: {
      type: [foodItemSchema],
      default: [],
    },
    notes: {
      type: String,
      trim: true,
    },
  },
  { _id: true },
);

const dietDaySchema = new Schema<IDietDay>(
  {
    dayOfWeek: {
      type: Number,
      required: true,
      min: 1,
      max: 7,
    },
    title: {
      type: String,
      trim: true,
    },
    meals: {
      type: [mealSchema],
      default: [],
    },
    nutritionSummary: {
      type: nutritionSchema,
      default: () => ({
        calories: 0,
        protein: 0,
        carbs: 0,
        fat: 0,
      }),
    },
    trainerNotes: {
      type: String,
      trim: true,
    },
  },
  { _id: false },
);

const dietPlanSchema = new Schema<IDietPlan>(
  {
    memberId: {
      type: Schema.Types.ObjectId,
      ref: 'Member',
      required: true,
      index: true,
    },
    trainerId: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      required: true,
    },
    branchId: {
      type: Schema.Types.ObjectId,
      ref: 'Branch',
      required: true,
      index: true,
    },
      assignmentGroupId: {
        type: String,
        trim: true,
        index: true,
      },

    name: {
      type: String,
      required: true,
      trim: true,
    },
    description: {
      type: String,
      trim: true,
    },
    startDate: {
      type: Date,
      required: true,
    },
    endDate: {
      type: Date,
    },
    targetNutrition: {
      type: nutritionSchema,
      default: () => ({
        calories: 0,
        protein: 0,
        carbs: 0,
        fat: 0,
      }),
    },
    days: {
      type: [dietDaySchema],
      default: [],
      validate: {
        validator: function (days: IDietDay[]) {
          const dayNumbers = days.map((day) => day.dayOfWeek);
          return new Set(dayNumbers).size === dayNumbers.length;
        },
        message: 'Duplicate diet plan days are not allowed',
      },
    },
    status: {
      type: String,
      enum: Object.values(DietPlanStatus),
      default: DietPlanStatus.ACTIVE,
      required: true,
    },
  },
  {
    timestamps: true,
  },
);

dietPlanSchema.index({
  memberId: 1,
  status: 1,
  startDate: -1,
});

dietPlanSchema.index({
  trainerId: 1,
  branchId: 1,
});

dietPlanSchema.index({
  assignmentGroupId: 1,
  status: 1,
});

export const DietPlan = mongoose.model<IDietPlan>(
  'DietPlan',
  dietPlanSchema,
);
