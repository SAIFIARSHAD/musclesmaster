import mongoose from 'mongoose';
import {
  Member,
  MemberStatus,
} from '../models/Member.model';
import {
  TrainerSession,
  TrainerSessionStatus,
  TrainerSessionType,
} from '../models/TrainerSession.model';
import { UserRole } from '../constants/roles.enum';

export interface TrainerSessionActor {
  userId: string;
  role: UserRole;
  branchId?: string;
}

const getAuthorizedMember = async (
  memberId: string,
  actor: TrainerSessionActor,
) => {
  if (!mongoose.Types.ObjectId.isValid(memberId)) {
    throw new Error('Invalid member ID');
  }

  if (actor.role !== UserRole.TRAINER) {
    throw new Error('Only trainers can manage training sessions');
  }

  const member = await Member.findById(memberId);

  if (!member || member.status !== MemberStatus.ACTIVE) {
    throw new Error('Active member not found');
  }

  if (member.trainerId?.toString() !== actor.userId) {
    throw new Error('You are not authorized for this member');
  }

  if (
    actor.branchId &&
    member.branchId.toString() !== actor.branchId
  ) {
    throw new Error('Member does not belong to your branch');
  }

  return member;
};

const checkSessionConflict = async (
  trainerId: string,
  memberId: string,
  startAt: Date,
  endAt: Date,
  excludeSessionId?: string,
) => {
  const baseQuery: Record<string, unknown> = {
    status: { $ne: TrainerSessionStatus.CANCELLED },
    startAt: { $lt: endAt },
    endAt: { $gt: startAt },
  };

  if (excludeSessionId) {
    baseQuery._id = {
      $ne: new mongoose.Types.ObjectId(excludeSessionId),
    };
  }

  const trainerConflict = await TrainerSession.findOne({
    ...baseQuery,
    trainerId,
  });

  if (trainerConflict) {
    throw new Error('Trainer already has another session at this time');
  }

  const memberConflict = await TrainerSession.findOne({
    ...baseQuery,
    memberId,
  });

  if (memberConflict) {
    throw new Error('Member already has another session at this time');
  }
};

const getAuthorizedSession = async (
  sessionId: string,
  actor: TrainerSessionActor,
) => {
  if (!mongoose.Types.ObjectId.isValid(sessionId)) {
    throw new Error('Invalid session ID');
  }

  if (actor.role !== UserRole.TRAINER) {
    throw new Error('Only trainers can manage training sessions');
  }

  const session = await TrainerSession.findOne({
    _id: sessionId,
    trainerId: actor.userId,
    ...(actor.branchId
      ? { branchId: actor.branchId }
      : {}),
  });

  if (!session) {
    throw new Error('Training session not found or access denied');
  }

  return session;
};

export const createTrainerSession = async (
  data: {
    memberId: string;
    title: string;
    sessionType?: TrainerSessionType;
    startAt: string;
    endAt: string;
    notes?: string;
  },
  actor: TrainerSessionActor,
) => {
  const member = await getAuthorizedMember(data.memberId, actor);

  const startAt = new Date(data.startAt);
  const endAt = new Date(data.endAt);

  if (startAt >= endAt) {
    throw new Error('End time must be later than start time');
  }

  await checkSessionConflict(
    actor.userId,
    data.memberId,
    startAt,
    endAt,
  );

  return TrainerSession.create({
    memberId: member._id,
    trainerId: actor.userId,
    branchId: member.branchId,
    title: data.title.trim(),
    sessionType: data.sessionType,
    startAt,
    endAt,
    notes: data.notes?.trim(),
  });
};

export const getTrainerSessions = async (
  actor: TrainerSessionActor,
) => {
  if (actor.role !== UserRole.TRAINER) {
    throw new Error('Only trainers can view training sessions');
  }

  return TrainerSession.find({
    trainerId: actor.userId,
    ...(actor.branchId
      ? { branchId: actor.branchId }
      : {}),
  })
    .populate('memberId', 'firstName lastName memberId mobile')
    .sort({ startAt: 1 });
};

export const getTrainerSessionById = async (
  sessionId: string,
  actor: TrainerSessionActor,
) => {
  const session = await getAuthorizedSession(sessionId, actor);

  return session.populate(
    'memberId',
    'firstName lastName memberId mobile',
  );
};

export const updateTrainerSession = async (
  sessionId: string,
  data: {
    title?: string;
    sessionType?: TrainerSessionType;

    startAt?: string;
    endAt?: string;
    notes?: string;
  },
  actor: TrainerSessionActor,
) => {
  const session = await getAuthorizedSession(sessionId, actor);

  if (
    session.status === TrainerSessionStatus.CANCELLED ||
    session.status === TrainerSessionStatus.COMPLETED
  ) {
    throw new Error('Completed or cancelled sessions cannot be edited');
  }

  const startAt = data.startAt
    ? new Date(data.startAt)
    : session.startAt;

  const endAt = data.endAt
    ? new Date(data.endAt)
    : session.endAt;

  if (startAt >= endAt) {
    throw new Error('End time must be later than start time');
  }

  if (data.startAt || data.endAt) {
    await checkSessionConflict(
      actor.userId,
      session.memberId.toString(),
      startAt,
      endAt,
      sessionId,
    );
  }

  if (data.title !== undefined) {
    session.title = data.title.trim();
  }

  if (data.sessionType !== undefined) {
    session.sessionType = data.sessionType;
  }

  session.startAt = startAt;
  session.endAt = endAt;

  if (data.notes !== undefined) {
    session.notes = data.notes.trim();
  }

  await session.save();

  return session;
};

export const cancelTrainerSession = async (
  sessionId: string,
  actor: TrainerSessionActor,
) => {
  const session = await getAuthorizedSession(sessionId, actor);

  if (session.status === TrainerSessionStatus.COMPLETED) {
    throw new Error('Completed sessions cannot be cancelled');
  }

  session.status = TrainerSessionStatus.CANCELLED;

  await session.save();

  return session;
};

export const completeTrainerSession = async (
  sessionId: string,
  actor: TrainerSessionActor,
) => {
  const session = await getAuthorizedSession(sessionId, actor);

  if (session.status === TrainerSessionStatus.CANCELLED) {
    throw new Error('Cancelled sessions cannot be completed');
  }

  if (session.status === TrainerSessionStatus.COMPLETED) {
    throw new Error('Session is already completed');
  }

  session.status = TrainerSessionStatus.COMPLETED;

  await session.save();

  return session;
};


export const getMyTrainerSessions = async (
  actor: TrainerSessionActor,
) => {
  if (actor.role !== UserRole.MEMBER) {
    throw new Error('Only members can view their training sessions');
  }

  const member = await Member.findOne({
    userId: actor.userId,
  });

  if (!member) {
    throw new Error('Member profile not found');
  }

  return TrainerSession.find({
    memberId: member._id,
  })
    .populate('trainerId', 'name email mobile')
    .sort({ startAt: 1 });
};

