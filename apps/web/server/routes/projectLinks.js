import { Router } from "express";

import {
  createProjectLink,
  deleteProjectLink,
  getProjectLinks,
  updateProjectLink,
} from "../controllers/projectLinksController";

// Addresses for the links of a project, under /project-links
const router = Router();

router.get("/", getProjectLinks);
router.post("/", createProjectLink);
router.put("/:id", updateProjectLink);
router.delete("/:id", deleteProjectLink);

export default router;
