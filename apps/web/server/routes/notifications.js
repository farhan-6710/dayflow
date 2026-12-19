import { Router } from "express";

import {
  createNotification,
  getNotifications,
  getNotificationsCount,
  getReminderSent,
  markNotificationRead,
} from "../controllers/notificationsController";

// Addresses for the bell and the notifications page, under /notifications
const router = Router();

router.get("/", getNotifications);
router.get("/count", getNotificationsCount);
router.get("/reminder-sent", getReminderSent);
router.post("/", createNotification);
router.patch("/:id", markNotificationRead);

export default router;
