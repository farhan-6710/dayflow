import { Router } from "express";

import { deleteAccount, requestPasswordReset, updateEmail, updatePassword } from "../controllers/accountController";
import {
  exchangeCode,
  getUser,
  login,
  logout,
  refreshSession,
  signup,
  startGoogleLogin,
} from "../controllers/authController";
import { protectDemoAccount } from "../lib/demoAccount";
import { emailTriesLimit, loginLimit, passwordTriesLimit, refreshLimit } from "../lib/rateLimits";
import { requireUser } from "../lib/requireUser";

const router = Router();

// These run by themselves or must always work, so they come before the login limit
router.post("/refresh", refreshLimit, refreshSession);
router.post("/logout", requireUser, logout);

router.use(loginLimit);

// For everyone
router.post("/login", emailTriesLimit, login);
router.post("/signup", signup);
router.post("/google", startGoogleLogin);
router.post("/exchange", exchangeCode);
router.post("/password-reset", requestPasswordReset);

// Only for signed-in users
router.get("/user", requireUser, getUser);
router.put("/password", requireUser, protectDemoAccount, passwordTriesLimit, updatePassword);
router.put("/email", requireUser, protectDemoAccount, updateEmail);
router.delete("/account", requireUser, protectDemoAccount, passwordTriesLimit, deleteAccount);

export default router;
