import bcrypt from 'bcryptjs';
import { User } from '../../models/user.js';
import { RefreshToken } from '../../models/refresh-token.js';
import { writeAuditLog } from '../../middleware/audit.js';
import { env } from '../../config/env.js';
import { defaultStaffPermissions, Roles } from '../../common/permissions.js';
import { normalizePhone, parseIdentifier } from '../../utils/identifier.js';
import {
  createAccessToken,
  createRefreshToken,
  hashToken
} from '../../utils/tokens.js';
import { serializeUser } from '../../utils/serializers.js';

const REFRESH_REUSE_GRACE_MS = 30 * 1000;
const DUMMY_HASH = bcrypt.hashSync('not-a-real-password', env.BCRYPT_ROUNDS);

async function findUser(identifier) {
  const parsed = parseIdentifier(identifier);
  if (!parsed) return null;
  return User.findOne(parsed.kind === 'email' ? { email: parsed.value } : { phone: parsed.value })
    .select('+passwordHash');
}

export async function registerStaff(input, meta) {
  const phone = input.phone ? normalizePhone(input.phone) : undefined;
  if (input.phone && !phone) {
    const error = new Error('Enter a valid 10-digit mobile number.');
    error.statusCode = 422;
    throw error;
  }

  let user;
  try {
    user = await User.create({
      name: input.name,
      email: input.email,
      phone,
      passwordHash: await bcrypt.hash(input.password, env.BCRYPT_ROUNDS),
      role: Roles.STAFF,
      permissions: defaultStaffPermissions,
      storeIds: [],
      isActive: false,
      approvalStatus: 'pending'
    });
  } catch (error) {
    if (error?.code === 11000) {
      const conflict = new Error('An account already uses this email or phone.');
      conflict.statusCode = 409;
      throw conflict;
    }
    throw error;
  }

  await writeAuditLog({
    action: 'auth.staff_registration_requested',
    entity: 'user',
    entityId: String(user._id),
    ip: meta.ip,
    userAgent: meta.userAgent,
    after: { name: user.name, email: user.email, phone: user.phone }
  });

  return { status: 'pending_approval' };
}

async function persistRefreshToken(userId, token) {
  await RefreshToken.create({
    tokenHash: hashToken(token),
    userId,
    expiresAt: new Date(Date.now() + parseRefreshTtl(env.REFRESH_TOKEN_TTL))
  });
}

function parseRefreshTtl(value) {
  const match = /^(\d+)([smhd])$/.exec(value);
  if (!match) return 30 * 24 * 60 * 60 * 1000;
  const units = { s: 1000, m: 60000, h: 3600000, d: 86400000 };
  return Number(match[1]) * units[match[2]];
}

export async function revokeAllForUser(userId) {
  await RefreshToken.updateMany(
    { userId, revokedAt: null },
    { $set: { revokedAt: new Date() } }
  );
}

export async function login({ identifier, password }) {
  const user = await findUser(identifier);
  const passwordOk = await bcrypt.compare(password, user?.passwordHash ?? DUMMY_HASH);
  if (!user || !passwordOk) {
    const error = new Error('Invalid credentials.');
    error.statusCode = 401;
    throw error;
  }
  if (!user.isActive) {
    const error = new Error(
      user.approvalStatus === 'pending'
        ? 'Your registration is awaiting admin approval.'
        : 'This account has been disabled. Please contact the owner.'
    );
    error.statusCode = 403;
    throw error;
  }

  const accessToken = createAccessToken(user);
  const refresh = createRefreshToken(user);
  await User.updateOne({ _id: user._id }, { $set: { lastLoginAt: new Date() } });
  await persistRefreshToken(user._id, refresh.token);
  await writeAuditLog({
    actorId: user._id,
    action: 'login',
    entity: 'user',
    entityId: user._id.toString()
  });

  return {
    user: serializeUser(user),
    accessToken,
    refreshToken: refresh.token
  };
}

export async function refresh(refreshToken) {
  const now = new Date();
  const tokenHash = hashToken(refreshToken);
  let stored = await RefreshToken.findOneAndUpdate(
    { tokenHash, revokedAt: null, expiresAt: { $gt: now } },
    { $set: { revokedAt: now } }
  );
  if (!stored) {
    stored = await RefreshToken.findOne({ tokenHash });
    if (!stored || stored.expiresAt <= now) {
      const error = new Error('Invalid refresh token.');
      error.statusCode = 401;
      throw error;
    }

    const withinGrace = stored.revokedAt &&
      now.getTime() - stored.revokedAt.getTime() <= REFRESH_REUSE_GRACE_MS;
    if (!withinGrace) {
      await revokeAllForUser(stored.userId);
      const error = new Error('Invalid refresh token.');
      error.statusCode = 401;
      throw error;
    }
  }

  const user = await User.findOne({ _id: stored.userId, isActive: true });
  if (!user) {
    const error = new Error('Invalid refresh token.');
    error.statusCode = 401;
    throw error;
  }

  const accessToken = createAccessToken(user);
  const replacement = createRefreshToken(user);
  await persistRefreshToken(user._id, replacement.token);
  await writeAuditLog({
    actorId: user._id,
    action: 'refresh_token_rotated',
    entity: 'user',
    entityId: user._id.toString()
  });

  return { accessToken, refreshToken: replacement.token };
}

export async function logout(refreshToken) {
  if (!refreshToken) return;
  await RefreshToken.updateOne(
    { tokenHash: hashToken(refreshToken), revokedAt: null },
    { $set: { revokedAt: new Date() } }
  );
}
