import { Router } from "express";

import { getPortalActivities, getPortalProjects, linkPortalUser } from "../controllers/portalController";

const router = Router();

router.post("/link", linkPortalUser);
router.get("/projects", getPortalProjects);
router.get("/activities", getPortalActivities);

export default router;
