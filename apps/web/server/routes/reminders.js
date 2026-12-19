import { Router } from "express";

import { createReminder, deleteReminder, getReminders, updateReminder } from "../controllers/remindersController";

// Addresses for reminders, under /reminders
const router = Router();

router.get("/", getReminders);
router.post("/", createReminder);
router.put("/:id", updateReminder);
router.delete("/:id", deleteReminder);

export default router;
