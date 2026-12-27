import { Router } from "express";

import { getNotifications, markNotificationRead } from "../controllers/notificationsController";

// Addresses for the notifications page, under /notifications
const router = Router();

router.get("/", getNotifications);
router.patch("/:id", markNotificationRead);

export default router;
