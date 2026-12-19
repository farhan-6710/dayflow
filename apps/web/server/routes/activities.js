import { Router } from "express";

import { getActivities, getOpenActivitiesCount } from "../controllers/activitiesController";

// Addresses for the activities of a project or client, under /activities
const router = Router();

router.get("/", getActivities);
router.get("/open-count", getOpenActivitiesCount);

export default router;
