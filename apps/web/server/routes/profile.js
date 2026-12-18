import { Router } from "express";

import { getProfile, getSettings, updateProfile, updateSettings } from "../controllers/profileController";

const router = Router();

router.get("/", getProfile);
router.put("/", updateProfile);
router.get("/settings", getSettings);
router.put("/settings", updateSettings);

export default router;
