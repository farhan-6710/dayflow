import { Router } from "express";

import { getPortalActivities, getPortalProjects, getPortalTasks, linkPortalUser } from "../controllers/portalController";

// Addresses for the client portal, under /portal
const router = Router();

router.post("/link", linkPortalUser);
router.get("/projects", getPortalProjects);
router.get("/activities", getPortalActivities);
router.get("/tasks", getPortalTasks);

export default router;
