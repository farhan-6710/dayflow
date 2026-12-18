import { Router } from "express";

import {
  createActivityCall,
  deleteActivityCall,
  updateActivityCall,
  updateActivityCallStatus,
} from "../controllers/activityCallsController";

const router = Router();

router.post("/", createActivityCall);
router.put("/:id", updateActivityCall);
router.patch("/:id", updateActivityCallStatus);
router.delete("/:id", deleteActivityCall);

export default router;
