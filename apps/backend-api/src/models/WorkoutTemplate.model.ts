
import mongoose, { Schema, Document } from 'mongoose';

import { UserRole } from '../constants/roles.enum';

export interface IWorkoutTemplateExercise {
  name: string;
  description?: string;
  sets: number;
  reps: string;
  restSeconds?: number;
  instructions?: string;
}

export interface IWorkoutTemplateDay {
  dayOfWeek: number;
  title?: string;
  isRestDay: boolean;
  exercises: IWorkoutTemplateExercise[];
  trainerNotes?: string;
}

export interface IWorkoutTemplate extends Document {
  createdBy: mongoose.Types.ObjectId;
  createdByRole: UserRole;

  branchId: mongoose.Types.ObjectId;

  name: string;
  description?: string;

  days: IWorkoutTemplateDay[];
  isActive: boolean;

  createdAt: Date;
  updatedAt: Date;
}

const templateExerciseSchema =
  new Schema<IWorkoutTemplateExercise>(
    {
      name: {
        type: String,
        required: true,
        trim: true,
      },
      description: {
        type: String,
        trim: true,
      },
      sets: {
        type: Number,
        required: true,
        min: 1,
      },
      reps: {
        type: String,
        required: true,
        trim: true,
      },
      restSeconds: {
        type: Number,
        min: 0,
        default: 60,
      },
      instructions: {
        type: String,
        trim: true,
      },
    },
    { _id: true },
  );

const templateDaySchema = new Schema<IWorkoutTemplateDay>(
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
    isRestDay: {
      type: Boolean,
      default: false,
    },
    exercises: {
      type: [templateExerciseSchema],
      default: [],
    },
    trainerNotes: {
      type: String,
      trim: true,
    },
  },
  { _id: false },
);

const workoutTemplateSchema = new Schema<IWorkoutTemplate>(
  {
    createdBy: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      required: true,
      index: true,
    },
    createdByRole: {
      type: String,
      enum: [
        UserRole.BRANCH_ADMIN,
        UserRole.TRAINER,
      ],
      required: true,
    },
    branchId: {
      type: Schema.Types.ObjectId,
      ref: 'Branch',
      required: true,
      index: true,
    },
    name: {
      type: String,
      required: true,
      trim: true,
      maxlength: 120,
    },
    description: {
      type: String,
      trim: true,
      maxlength: 1000,
    },
    days: {
      type: [templateDaySchema],
      default: [],
      validate: {
        validator: function (days: IWorkoutTemplateDay[]) {
          const dayNumbers = days.map((day) => day.dayOfWeek);
          return new Set(dayNumbers).size === dayNumbers.length;
        },
        message: 'Duplicate workout days are not allowed',
      },
    },
    isActive: {
      type: Boolean,
      default: true,
    },
  },
  {
    timestamps: true,
  },
);

// Creator's templates, ordered by latest update.
workoutTemplateSchema.index({
  createdBy: 1,
  isActive: 1,
  updatedAt: -1,
});

// Branch-wide template visibility.
workoutTemplateSchema.index({
  branchId: 1,
  isActive: 1,
  updatedAt: -1,
});

export const WorkoutTemplate = mongoose.model<IWorkoutTemplate>(
  'WorkoutTemplate',
  workoutTemplateSchema,
);
