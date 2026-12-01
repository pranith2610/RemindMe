const crypto = require('crypto');
const jwt = require('jsonwebtoken');
const config = require('../config/env');

function hashToken(rawToken) {
  return crypto.createHash('sha256').update(rawToken).digest('hex');
}

function generateOpaqueToken() {
  return crypto.randomBytes(32).toString('hex');
}

function signAccessToken(user) {
  return jwt.sign(
    { sub: user.id, email: user.email, type: 'access' },
    config.jwtAccessSecret,
    { expiresIn: config.jwtAccessTtl }
  );
}

function signRefreshToken(user, tokenId) {
  return jwt.sign(
    { sub: user.id, jti: tokenId, type: 'refresh' },
    config.jwtRefreshSecret,
    { expiresIn: config.jwtRefreshTtl }
  );
}

function verifyAccessToken(token) {
  const payload = jwt.verify(token, config.jwtAccessSecret);
  if (payload.type !== 'access') {
    throw new Error('Invalid token type');
  }
  return payload;
}

function verifyRefreshToken(token) {
  const payload = jwt.verify(token, config.jwtRefreshSecret);
  if (payload.type !== 'refresh') {
    throw new Error('Invalid token type');
  }
  return payload;
}

module.exports = {
  hashToken,
  generateOpaqueToken,
  signAccessToken,
  signRefreshToken,
  verifyAccessToken,
  verifyRefreshToken,
};
