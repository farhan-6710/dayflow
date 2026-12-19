import { Router } from "express";

import {
  createProject,
  deleteProject,
  getProject,
  getProjects,
  reorderProjects,
  updateProject,
  updateProjectStatus,
} from "../controllers/projectsController";

// Addresses for projects, under /projects
const router = Router();

router.get("/", getProjects);
router.get("/:id", getProject);
router.post("/", createProject);
router.put("/order", reorderProjects);
router.put("/:id", updateProject);
router.patch("/:id", updateProjectStatus);
router.delete("/:id", deleteProject);

export default router;
