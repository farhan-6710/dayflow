import { Router } from "express";

import { askAssistant } from "../controllers/assistantController";

// Address of the Flowy assistant, under /assistant
const router = Router();

router.post("/", askAssistant);

export default router;
