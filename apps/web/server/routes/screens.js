import { Router } from "express";

import { getAnalyticsStats } from "../controllers/analyticsController";
import {
  getActivitySnapshot,
  getDashboardStats,
  getTaskCompletion,
  getWeeklyInsights,
} from "../controllers/dashboardController";
import { getHomeTasks } from "../controllers/homeTasksController";
import { getUnreadNotifications } from "../controllers/notificationsController";
import { checkPortalAccess } from "../controllers/portalController";

// Each address answers exactly what one part of a screen shows
const router = Router();

router.get("/dashboard-stats", getDashboardStats);
router.get("/task-completion", getTaskCompletion);
router.get("/weekly-insights", getWeeklyInsights);
router.get("/activity-snapshot", getActivitySnapshot);
router.get("/unread-notifications", getUnreadNotifications);
router.get("/analytics-stats", getAnalyticsStats);
router.post("/portal-access", checkPortalAccess); // POST, as it also connects a new client
router.get("/home-tasks", getHomeTasks); // only the mobile app

export default router;
