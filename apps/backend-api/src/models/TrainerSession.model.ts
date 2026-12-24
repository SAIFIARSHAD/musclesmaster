
import mongoose, { Schema, Document } from 'mongoose';

export enum TrainerSessionStatus {
  SCHEDULED = 'SCHEDULED',
  COMPLETED = 'COMPLETED',
  CANCELLED = 'CANCELLED',
}

export enum TrainerSessionType {
  PERSONAL_TRAINING = 'PERSONAL_TRAINING',
  STRENGTH_TRAINING = 'STRENGTH_TRAINING',
  CARDIO = 'CARDIO',
  FLEXIBILITY = 'FLEXIBILITY',
  GENERAL = 'GENERAL',
}

export interface ITrainerSession extends Document {
  memberId: mongoose.Types.ObjectId;
  trainerId: mongoose.Types.ObjectId;
  branchId: mongoose.Types.ObjectId;

  title: string;
  sessionType: TrainerSessionType;

  startAt: Date;
  endAt: Date;

  notes?: string;
  status: TrainerSessionStatus;

  createdAt: Date;
  updatedAt: Date;
}

const trainerSessionSchema = new Schema<ITrainerSession>(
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
      index: true,
    },
    branchId: {
      type: Schema.Types.ObjectId,
      ref: 'Branch',
      required: true,
      index: true,
    },
    title: {
      type: String,
      required: true,
      trim: true,
      maxlength: 120,
    },
    sessionType: {
      type: String,
      enum: Object.values(TrainerSessionType),
      default: TrainerSessionType.GENERAL,
      required: true,
    },
    startAt: {
      type: Date,
      required: true,
    },
    endAt: {
      type: Date,
      required: true,
    },
    notes: {
      type: String,
      trim: true,
      maxlength: 1000,
    },
    status: {
      type: String,
      enum: Object.values(TrainerSessionStatus),
      default: TrainerSessionStatus.SCHEDULED,
      required: true,
    },
  },
  {
    timestamps: true,
  },
);

trainerSessionSchema.index({
  trainerId: 1,
  branchId: 1,
  startAt: 1,
});

trainerSessionSchema.index({
  memberId: 1,
  startAt: -1,
});

trainerSessionSchema.index({
  branchId: 1,
  status: 1,
  startAt: 1,
});

export const TrainerSession = mongoose.model<ITrainerSession>(
  'TrainerSession',
  trainerSessionSchema,
);
