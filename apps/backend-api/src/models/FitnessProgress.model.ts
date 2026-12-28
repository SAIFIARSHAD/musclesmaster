
import mongoose, { Document, Schema } from 'mongoose';

export interface IFitnessMeasurements {
  chest?: number;
  waist?: number;
  hips?: number;
  arms?: number;
  thighs?: number;
}

export interface IFitnessProgress extends Document {
  memberId: mongoose.Types.ObjectId;
  trainerId: mongoose.Types.ObjectId;

  height?: number;
  weight: number;
  bodyFatPercentage?: number;

  measurements?: IFitnessMeasurements;

  fitnessGoal?: string;
  targetWeight?: number;
  notes?: string;

  recordedAt: Date;
  createdAt: Date;
  updatedAt: Date;
}

const fitnessMeasurementsSchema = new Schema<IFitnessMeasurements>(
  {
    chest: { type: Number, min: 0 },
    waist: { type: Number, min: 0 },
    hips: { type: Number, min: 0 },
    arms: { type: Number, min: 0 },
    thighs: { type: Number, min: 0 },
  },
  { _id: false },
);

const fitnessProgressSchema = new Schema<IFitnessProgress>(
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

    height: {
      type: Number,
      min: 1,
    },

    weight: {
      type: Number,
      required: true,
      min: 1,
    },

    bodyFatPercentage: {
      type: Number,
      min: 0,
      max: 100,
    },

    measurements: {
      type: fitnessMeasurementsSchema,
      default: undefined,
    },

    fitnessGoal: {
      type: String,
      trim: true,
    },

    targetWeight: {
      type: Number,
      min: 1,
    },

    notes: {
      type: String,
      trim: true,
      maxlength: 1000,
    },

    recordedAt: {
      type: Date,
      required: true,
      default: Date.now,
    },
  },
  {
    timestamps: true,
  },
);

fitnessProgressSchema.index({
  memberId: 1,
  recordedAt: -1,
});

fitnessProgressSchema.index({
  trainerId: 1,
  memberId: 1,
});

export const FitnessProgress = mongoose.model<IFitnessProgress>(
  'FitnessProgress',
  fitnessProgressSchema,
);
