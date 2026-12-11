
import mongoose, { Schema, Document } from 'mongoose';

export enum ExerciseScope {
  COMMON = 'COMMON',
  BRANCH = 'BRANCH',
}

export interface IExercise extends Document {
  name: string;
  description?: string;
  category: string;
  muscleGroup: string[];
  equipment: string[];
  instructions?: string;
  imageUrl?: string;

  scope: ExerciseScope;
  branchId?: mongoose.Types.ObjectId | null;
  createdBy: mongoose.Types.ObjectId;

  isActive: boolean;
  createdAt: Date;
  updatedAt: Date;
}

const exerciseSchema = new Schema<IExercise>(
  {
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
    category: {
      type: String,
      required: true,
      trim: true,
      maxlength: 80,
    },
    muscleGroup: {
      type: [String],
      required: true,
      default: [],
    },
    equipment: {
      type: [String],
      default: [],
    },
    instructions: {
      type: String,
      trim: true,
      maxlength: 2000,
    },
    imageUrl: {
      type: String,
      trim: true,
    },
    scope: {
      type: String,
      enum: Object.values(ExerciseScope),
      required: true,
    },
    branchId: {
      type: Schema.Types.ObjectId,
      ref: 'Branch',
      default: null,
    },
    createdBy: {
      type: Schema.Types.ObjectId,
      ref: 'User',
      required: true,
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

// Common exercises must not belong to a specific branch.
// Branch exercises must have a valid branch ID.
exerciseSchema.pre('validate', function () {
  if (this.scope === ExerciseScope.COMMON) {
    this.branchId = null;
  }

  if (
    this.scope === ExerciseScope.BRANCH &&
    !this.branchId
  ) {
    this.invalidate(
      'branchId',
      'Branch ID is required for branch-specific exercises',
    );
  }
});

// Exercise Library filtering indexes.
exerciseSchema.index({
  scope: 1,
  branchId: 1,
  isActive: 1,
});

exerciseSchema.index({
  category: 1,
  isActive: 1,
});

exerciseSchema.index({
  muscleGroup: 1,
  isActive: 1,
});

exerciseSchema.index({
  name: 'text',
  description: 'text',
});

export const Exercise = mongoose.model<IExercise>(
  'Exercise',
  exerciseSchema,
);
