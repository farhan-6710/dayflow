import { createHash } from "node:crypto";

import { ipKeyGenerator, rateLimit } from "express-rate-limit";

import { isFilled } from "./isFilled";

const FIFTEEN_MINUTES = 15 * 60 * 1000;
const TOO_MANY_TRIES = { error: "Too many tries. Wait a few minutes and try again." };

// The address of the visitor. Cloudflare stands in front of our host and always sets this header itself.
// It is only missing on a developer's computer
const getVisitorAddress = (req) => ipKeyGenerator(req.headers["cf-connecting-ip"] ?? req.ip);

// Login routes: slows down someone who is guessing passwords. Counted per address
export const loginLimit = rateLimit({
  windowMs: FIFTEEN_MINUTES,
  limit: 100,
  keyGenerator: getVisitorAddress,
  standardHeaders: true,
  legacyHeaders: false,
  message: TOO_MANY_TRIES,
});

// Renewing a login happens by itself, about once an hour in every app. A whole office shares one address,
// so it has its own, higher limit
export const refreshLimit = rateLimit({
  windowMs: FIFTEEN_MINUTES,
  limit: 1000,
  keyGenerator: getVisitorAddress,
  standardHeaders: true,
  legacyHeaders: false,
  message: TOO_MANY_TRIES,
});

// Wrong passwords for one email, from any address. Without an email the sign-in is refused anyway.
// Counted by a hash, so a very long text takes no space
export const emailTriesLimit = rateLimit({
  windowMs: FIFTEEN_MINUTES,
  limit: 10,
  skip: (req) => !isFilled(req.body.email),
  keyGenerator: (req) => createHash("sha256").update(req.body.email.trim().toLowerCase()).digest("hex"),
  skipSuccessfulRequests: true,
  standardHeaders: true,
  legacyHeaders: false,
  message: TOO_MANY_TRIES,
});

// Wrong passwords of someone who is signed in, when they change it or delete their account. Counted per user
export const passwordTriesLimit = rateLimit({
  windowMs: FIFTEEN_MINUTES,
  limit: 10,
  keyGenerator: (_req, res) => res.locals.userId,
  skipSuccessfulRequests: true,
  standardHeaders: true,
  legacyHeaders: false,
  message: TOO_MANY_TRIES,
});

// Google Meet links: each one is an event in our own Google Calendar. Counted per user
const meetLinkLimit = rateLimit({
  windowMs: 60 * 60 * 1000,
  limit: 10,
  keyGenerator: (_req, res) => res.locals.userId,
  standardHeaders: true,
  legacyHeaders: false,
  handler: (_req, _res, next) => next(new Error("You created a lot of Google Meet links. Wait an hour and try again.")),
});

// Count one Google Meet link. Throws when the user had too many. The controller calls it, because only
// the controller knows if a meeting needs a new link
export function countMeetLink(req, res) {
  return new Promise((done, fail) => {
    meetLinkLimit(req, res, (error) => (error ? fail(error) : done()));
  });
}

// Chat with a client. Counted per user
export const messageLimit = rateLimit({
  windowMs: 60 * 1000,
  limit: 60,
  keyGenerator: (_req, res) => res.locals.userId,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: "Too many messages at once. Wait a minute and try again." },
});

// Assistant: one question takes up to 6 requests. Counted per user, so a fault in an app can't use up someone's quota
export const assistantLimit = rateLimit({
  windowMs: 60 * 1000,
  limit: 30,
  keyGenerator: (_req, res) => res.locals.userId,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: "Too many questions at once. Wait a minute and try again." },
});
