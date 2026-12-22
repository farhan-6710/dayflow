import { Router } from "express";

import { createTask, deleteTask, getTasks, reorderTasks, updateTask } from "../controllers/tasksController";

// Addresses for the tasks in My Calendar, under /tasks
const router = Router();

router.get("/", getTasks);
router.post("/", createTask);
router.put("/order", reorderTasks);
router.put("/:id", updateTask);
router.delete("/:id", deleteTask);

export default router;
