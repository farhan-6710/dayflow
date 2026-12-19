import { Router } from "express";

import { getProfile, getSettings, updateProfile, updateSettings } from "../controllers/profileController";

// Addresses for the user's profile and settings, under /profile
const router = Router();

router.get("/", getProfile);
router.put("/", updateProfile);
router.get("/settings", getSettings);
router.put("/settings", updateSettings);

export default router;
