
import mongoose, { Schema, Document } from 'mongoose';

export enum WorkoutPlanStatus {
  ACTIVE = 'ACTIVE',
  INACTIVE = 'INACTIVE',
  COMPLETED = 'COMPLETED',
}

export interface IWorkoutExercise {
  _id?: mongoose.Types.ObjectId;
  name: string;
  description?: string;
  sets: number;
  reps: string;
  restSeconds?: number;
  instructions?: string;
  
}

export interface IWorkoutDay {
  dayOfWeek: number;
  title?: string;
  isRestDay: boolean;
  exercises: IWorkoutExercise[];
  trainerNotes?: string;
}

export interface IWorkoutPlan extends Document {
  memberId: mongoose.Types.ObjectId;
  trainerId: mongoose.Types.ObjectId;
  branchId: mongoose.Types.ObjectId;

  name: string;
  description?: string;

  startDate: Date;
  endDate?: Date;

  days: IWorkoutDay[];
  status: WorkoutPlanStatus;

  createdAt: Date;
  updatedAt: Date;
}

const exerciseSchema = new Schema<IWorkoutExercise>(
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

const workoutDaySchema = new Schema<IWorkoutDay>(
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
  type: [exerciseSchema],
  default: [],
},
    trainerNotes: {
      type: String,
      trim: true,
    },
  },
  { _id: false },
);

const workoutPlanSchema = new Schema<IWorkoutPlan>(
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
    days: {
      type: [workoutDaySchema],
      default: [],
      validate: {
        validator: function (days: IWorkoutDay[]) {
          const dayNumbers = days.map((day) => day.dayOfWeek);
          return new Set(dayNumbers).size === dayNumbers.length;
        },
        message: 'Duplicate workout days are not allowed',
      },
    },
    status: {
      type: String,
      enum: Object.values(WorkoutPlanStatus),
      default: WorkoutPlanStatus.ACTIVE,
      required: true,
    },
  },
  {
    timestamps: true,
  },
);

workoutPlanSchema.index({
  memberId: 1,
  status: 1,
  startDate: -1,
});

workoutPlanSchema.index({
  trainerId: 1,
  branchId: 1,
});

export const WorkoutPlan = mongoose.model<IWorkoutPlan>(
  'WorkoutPlan',
  workoutPlanSchema,
);
