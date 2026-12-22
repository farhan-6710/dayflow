import { Router } from "express";

import {
  createActivityMessage,
  deleteActivityMessage,
  getActivityMessages,
  reactToActivityMessage,
  updateActivityMessage,
} from "../controllers/activityMessagesController";
import { messageLimit } from "../lib/rateLimits";

// Addresses for the chat of a project, under /activities/messages
const router = Router();

router.get("/", getActivityMessages);
router.post("/", messageLimit, createActivityMessage);
router.put("/:id", messageLimit, updateActivityMessage);
router.put("/:id/reaction", messageLimit, reactToActivityMessage);
router.delete("/:id", deleteActivityMessage);

export default router;
