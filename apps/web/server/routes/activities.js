import { Router } from "express";

import { getActivities, getOpenActivitiesCount } from "../controllers/activitiesController";

const router = Router();

router.get("/", getActivities);
router.get("/open-count", getOpenActivitiesCount);

export default router;
