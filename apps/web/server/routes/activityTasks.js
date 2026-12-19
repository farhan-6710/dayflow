import { Router } from "express";

import {
  createActivityTask,
  deleteActivityTask,
  updateActivityTask,
  updateActivityTaskStatus,
} from "../controllers/activityTasksController";

// Addresses for tasks on a client project, under /activities/tasks
const router = Router();

router.post("/", createActivityTask);
router.put("/:id", updateActivityTask);
router.patch("/:id", updateActivityTaskStatus);
router.delete("/:id", deleteActivityTask);

export default router;
