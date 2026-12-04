
import mongoose from 'mongoose';
import QRCode from 'qrcode';

import { Member } from '../models/Member.model';
import { Branch } from '../models/Branch.model';
import { UserRole } from '../constants/roles.enum';
import { generateQrToken } from '../utils/qrGenerator';

export interface MemberQrActor {
  userId: string;
  role: UserRole;
  branchId?: string;
}

const fail = (message: string, statusCode = 400): never => {
  throw Object.assign(new Error(message), { statusCode });
};

export const generateMemberQr = async (
  memberId: string,
  actor: MemberQrActor,
) => {
  if (!mongoose.isValidObjectId(memberId)) {
    return fail('Invalid member ID.', 400);
  }

  if (
    ![
      UserRole.SUPER_ADMIN,
      UserRole.BRANCH_ADMIN,
      UserRole.RECEPTION,
    ].includes(actor.role)
  ) {
    return fail('You are not authorized to generate member QR.', 403);
  }

  const member = await Member.findById(memberId);

  if (!member) {
    return fail('Member not found.', 404);
  }

  if (
    actor.role !== UserRole.SUPER_ADMIN &&
    (!actor.branchId || String(member.branchId) !== actor.branchId)
  ) {
    return fail(
      'You can generate QR only for members in your assigned branch.',
      403,
    );
  }

  const branch = await Branch.findOne({
    _id: member.branchId,
    isActive: true,
  });

  if (!branch) {
    return fail('Member branch is not active.', 400);
  }

  // Generate a secure random QR token.
  const { token, tokenHash } = generateQrToken();

  // QR token validity: 5 minutes.
  const qrTokenExpiresAt = new Date(
    Date.now() + 5 * 60 * 1000,
  );

  // Generate QR image containing the secure member token.
  const qrCodeDataUrl = await QRCode.toDataURL(token, {
    errorCorrectionLevel: 'H',
    type: 'image/png',
    width: 300,
    margin: 2,
  });

  // Store only the hashed token and its expiry.
  // Generating a new QR invalidates the previous token.
  member.qrTokenHash = tokenHash;
  member.qrTokenExpiresAt = qrTokenExpiresAt;

  await member.save();

  return {
    memberId: member.memberId,
    qrToken: token,
    qrCodeDataUrl,
    qrTokenExpiresAt,
    message: 'Member QR code generated successfully.',
  };
};

/**
 * Generate QR for the currently logged-in member.
 * Member ID is resolved using authenticated userId.
 */
export const generateMyMemberQr = async (
  actor: MemberQrActor,
) => {
  if (actor.role !== UserRole.MEMBER) {
    return fail(
      'Only members can generate their own QR code.',
      403,
    );
  }

  // Never accept memberId from the client.
  const member = await Member.findOne({
    userId: actor.userId,
  });

  if (!member) {
    return fail('Member record not found.', 404);
  }

  const branch = await Branch.findOne({
    _id: member.branchId,
    isActive: true,
  });

  if (!branch) {
    return fail('Member branch is not active.', 400);
  }

  // Generate a new secure QR token.
  const { token, tokenHash } = generateQrToken();

  // QR token validity: 5 minutes.
  const qrTokenExpiresAt = new Date(
    Date.now() + 5 * 60 * 1000,
  );

  const qrCodeDataUrl = await QRCode.toDataURL(token, {
    errorCorrectionLevel: 'H',
    type: 'image/png',
    width: 300,
    margin: 2,
  });

  // Save only the hashed token.
  // Previous QR automatically becomes invalid.
  member.qrTokenHash = tokenHash;
  member.qrTokenExpiresAt = qrTokenExpiresAt;

  await member.save();

  return {
    memberId: member.memberId,
    qrToken: token,
    qrCodeDataUrl,
    qrTokenExpiresAt,
    message: 'Your QR code generated successfully.',
  };
};
