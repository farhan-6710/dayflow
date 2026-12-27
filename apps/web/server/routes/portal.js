import { Router } from "express";

import { getPortalActivities, getPortalProjects, getPortalTasks } from "../controllers/portalController";

// Addresses for the client portal, under /portal
const router = Router();

router.get("/projects", getPortalProjects);
router.get("/activities", getPortalActivities);
router.get("/tasks", getPortalTasks);

export default router;
