import { Router } from "express";

import { getProfile, getSettings, updateProfile, updateSettings } from "../controllers/profileController";
import { protectDemoAccount } from "../lib/demoAccount";

// Addresses for the user's profile and settings, under /profile
const router = Router();

router.get("/", getProfile);
router.put("/", protectDemoAccount, updateProfile);
router.get("/settings", getSettings);
router.put("/settings", updateSettings);

export default router;
