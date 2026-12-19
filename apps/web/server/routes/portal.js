import { Router } from "express";

import { getPortalActivities, getPortalProjects, linkPortalUser } from "../controllers/portalController";

// Addresses for the client portal, under /portal
const router = Router();

router.post("/link", linkPortalUser);
router.get("/projects", getPortalProjects);
router.get("/activities", getPortalActivities);

export default router;
