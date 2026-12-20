import { Router } from "express";

import {
  getNotifications,
  getNotificationsCount,
  markNotificationRead,
} from "../controllers/notificationsController";

// Addresses for the bell and the notifications page, under /notifications
const router = Router();

router.get("/", getNotifications);
router.get("/count", getNotificationsCount);
router.patch("/:id", markNotificationRead);

export default router;
