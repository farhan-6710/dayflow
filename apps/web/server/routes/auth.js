import { Router } from "express";

import { requestPasswordReset, updateEmail, updatePassword } from "../controllers/accountController";
import {
  exchangeCode,
  getUser,
  login,
  logout,
  refreshSession,
  signup,
  startGoogleLogin,
} from "../controllers/authController";
import { requireUser } from "../lib/requireUser";

const router = Router();

// For everyone
router.post("/login", login);
router.post("/signup", signup);
router.post("/google", startGoogleLogin);
router.post("/exchange", exchangeCode);
router.post("/refresh", refreshSession);
router.post("/password-reset", requestPasswordReset);

// Only for signed-in users
router.get("/user", requireUser, getUser);
router.post("/logout", requireUser, logout);
router.put("/password", requireUser, updatePassword);
router.put("/email", requireUser, updateEmail);

export default router;
