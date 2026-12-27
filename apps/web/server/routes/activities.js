import { Router } from "express";

import { getActivities } from "../controllers/activitiesController";

// Addresses for the activities of a project or client, under /activities
const router = Router();

router.get("/", getActivities);

export default router;
