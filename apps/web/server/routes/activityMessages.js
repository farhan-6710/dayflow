import { Router } from "express";

import { createActivityMessage, getActivityMessages } from "../controllers/activityMessagesController";
import { messageLimit } from "../rateLimits";

const router = Router();

router.get("/", getActivityMessages);
router.post("/", messageLimit, createActivityMessage);

export default router;
