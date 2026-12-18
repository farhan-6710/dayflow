import { Router } from "express";

import {
  createActivityMeeting,
  deleteActivityMeeting,
  getActivityMeeting,
  updateActivityMeeting,
  updateActivityMeetingStatus,
} from "../controllers/activityMeetingsController";

const router = Router();

router.get("/:id", getActivityMeeting);
router.post("/", createActivityMeeting);
router.put("/:id", updateActivityMeeting);
router.patch("/:id", updateActivityMeetingStatus);
router.delete("/:id", deleteActivityMeeting);

export default router;
