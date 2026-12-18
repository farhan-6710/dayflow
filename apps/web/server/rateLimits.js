import { rateLimit } from "express-rate-limit";

// Login routes: slows down someone who is guessing passwords. Counted per address
export const loginLimit = rateLimit({
  windowMs: 15 * 60 * 1000,
  limit: 100,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: "Too many tries. Wait a few minutes and try again." },
});

// Chat with a client. Counted per user
export const messageLimit = rateLimit({
  windowMs: 60 * 1000,
  limit: 60,
  keyGenerator: (_req, res) => res.locals.userId,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: "Too many messages at once. Wait a minute and try again." },
});

// Assistant: one question takes up to 6 requests. Counted per user, so nobody uses up the free quota alone
export const assistantLimit = rateLimit({
  windowMs: 60 * 1000,
  limit: 30,
  keyGenerator: (_req, res) => res.locals.userId,
  standardHeaders: true,
  legacyHeaders: false,
  message: { error: "Too many questions at once. Wait a minute and try again." },
});
