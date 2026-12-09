
import mongoose, { Document, Schema } from 'mongoose';

export interface IExerciseProgress {
  dayOfWeek: number;
  exerciseId: mongoose.Types.ObjectId;
  isCompleted: boolean;
  completedAt?: Date | null;
  sessionDate: string;
  _id?: mongoose.Types.ObjectId;
}

export interface IWorkoutProgress extends Document {
  memberId: mongoose.Types.ObjectId;
  workoutPlanId: mongoose.Types.ObjectId;
  exerciseProgress: IExerciseProgress[];
  createdAt: Date;
  updatedAt: Date;
}

const exerciseProgressSchema = new Schema<IExerciseProgress>(
  {
    dayOfWeek: {
      type: Number,
      required: true,
      min: 1,
      max: 7,
    },
    exerciseId: {
      type: Schema.Types.ObjectId,
      required: true,
    },
    isCompleted: {
      type: Boolean,
      default: false,
    },
    completedAt: {
      type: Date,
      default: null,
    },
    sessionDate: {
  type: String,
  required: true,
},
  },
  { _id: false },
);

const workoutProgressSchema = new Schema<IWorkoutProgress>(
  {
    memberId: {
      type: Schema.Types.ObjectId,
      ref: 'Member',
      required: true,
    },
    workoutPlanId: {
      type: Schema.Types.ObjectId,
      ref: 'WorkoutPlan',
      required: true,
    },
    exerciseProgress: {
      type: [exerciseProgressSchema],
      default: [],
    },
  },
  {
    timestamps: true,
  },
);

// One progress document per member per workout plan.
workoutProgressSchema.index(
  { memberId: 1, workoutPlanId: 1 },
  { unique: true },
);

export const WorkoutProgress = mongoose.model<IWorkoutProgress>(
  'WorkoutProgress',
  workoutProgressSchema,
);
