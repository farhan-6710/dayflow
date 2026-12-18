import { Router } from "express";

import { createReminder, deleteReminder, getReminders, updateReminder } from "../controllers/remindersController";

const router = Router();

router.get("/", getReminders);
router.post("/", createReminder);
router.put("/:id", updateReminder);
router.delete("/:id", deleteReminder);

export default router;
